module ExecuteStage #(
    parameter DATA_WIDTH       = `PC_WIDTH,     // general 32-bit datapath width
    parameter ADDR_WIDTH       = `PC_WIDTH,     // AXI address width
    parameter PC_WIDTH         = `PC_WIDTH,     // PC / pc_target / jalr_pc width
    parameter PC_SRC_WIDTH     = `PC_SRC_WIDTH, // width of pc_src select
    parameter OPCODE_WIDTH     = 7,             // covers `OPCODE_* (7-bit)
    parameter FUNCT3_WIDTH     = 3,             // covers `FUNCT3_* (3-bit)
    parameter RESULT_SRC_WIDTH = 3,             // covers `RESULT_* (3-bit)
    parameter ALU_CTRL_WIDTH   = 6,             // covers up to `ALU_MULU = 6'd42
    parameter AXI_RESP_WIDTH   = 2,             // covers `AXI_RESP_* (2-bit)
    parameter STATE_WIDTH      = 3,             // DataBus_AXI4Lite internal FSM width
    parameter WSTRB_WIDTH      = DATA_WIDTH/8   // covers `WSTRB_* (one bit per byte lane)
) (
    input  logic                        clk,
    input  logic                        rst_n,

    //-----------------------------------------------------------
    // ID/EX pipeline register inputs
    //-----------------------------------------------------------
    input  logic [OPCODE_WIDTH-1:0]     op_code_ie,
    input  logic [FUNCT3_WIDTH-1:0]     fn_3_ie,
    input  logic                        mem_wr_ie,
    input  logic                        mem_r_ie,
    input  logic                        alu_src_ie,
    input  logic [ALU_CTRL_WIDTH-1:0]   alu_ctrl_ie,
    input  logic [RESULT_SRC_WIDTH-1:0] result_src_ie,
    input  logic [DATA_WIDTH-1:0]       rd_1_ie,
    input  logic [DATA_WIDTH-1:0]       rd_2_ie,
    input  logic [PC_WIDTH-1:0]         pc_out_ie,
    input  logic [DATA_WIDTH-1:0]       imm_ex_ie,
    input  logic [PC_WIDTH-1:0]         pc_next_ie,

    //-----------------------------------------------------------
    // From Instruction Decoder / Trap Handler
    //-----------------------------------------------------------
    input  logic                        inst_decoder_mret,
    input  logic                        trap_taken,

    //-----------------------------------------------------------
    // Forwarding (from Hazard Unit)
    //-----------------------------------------------------------
    input  logic    fw_1_ie,
    input  logic    fw_2_ie,




    //-----------------------------------------------------------
    // CSR read data
    //-----------------------------------------------------------
    input  logic [DATA_WIDTH-1:0]       csr_rdata,

    //-----------------------------------------------------------
    // AXI4-Lite master interface
    //-----------------------------------------------------------
    output logic [ADDR_WIDTH-1:0]       d_axi_araddr,
    output logic                        d_axi_arvalid,
    input  logic                        d_axi_arready,

    input  logic [DATA_WIDTH-1:0]       d_axi_rdata,
    input  logic [AXI_RESP_WIDTH-1:0]   d_axi_rresp,
    input  logic                        d_axi_rvalid,
    output logic                        d_axi_rready,

    output logic [ADDR_WIDTH-1:0]       d_axi_awaddr,
    output logic                        d_axi_awvalid,
    input  logic                        d_axi_awready,

    output logic [DATA_WIDTH-1:0]       d_axi_wdata,
    output logic [WSTRB_WIDTH-1:0]      d_axi_wstrb,
    output logic                        d_axi_wvalid,
    input  logic                        d_axi_wready,

    input  logic [AXI_RESP_WIDTH-1:0]   d_axi_bresp,
    input  logic                        d_axi_bvalid,
    output logic                        d_axi_bready,

    //-----------------------------------------------------------
    // Outputs to other stages
    //-----------------------------------------------------------
    output logic [PC_SRC_WIDTH-1:0]     pc_src,
    output logic [PC_WIDTH-1:0]         pc_target_o,
    output logic [PC_WIDTH-1:0]         jalr_pc,
    output logic                        inst_addr_misaligned,
    output logic [PC_WIDTH-1:0]         misalign_target_addr,
    output logic [DATA_WIDTH-1:0]       load_data,
    output logic                        stall_d,
    output logic                        load_fault,
    output logic                        store_fault,
    output logic                        md_busy, md_req, branch_taken_o,
    output logic [DATA_WIDTH-1:0]       result,
    output logic [DATA_WIDTH-1:0]       bad_address,
    output logic                        misalign_load,misalign_store
);

    //-----------------------------------------------------------
    // Internal signals
    //-----------------------------------------------------------
    logic [DATA_WIDTH-1:0] data_1;       // FW_1 output -> ALU data_1
    logic [DATA_WIDTH-1:0] data_2_fw2;   // FW_2 output -> forwarded rd_2
    logic [DATA_WIDTH-1:0] data_2;       // ALU_SRC mux output -> ALU data_2 / DataBus rd2

    logic [DATA_WIDTH-1:0] alu_result;
    logic                   branch_taken;
    logic [PC_WIDTH-1:0]    pc_target;
    logic [DATA_WIDTH-1:0]  md_result;
    logic [ALU_CTRL_WIDTH-1:0]   alu_op;

    //----------------------------------------------------------
    // Registered copy of alu_result, one cycle delayed.
    // Breaks the FW_1/FW_2 -> ALU comb loop.
    //
    // IMPORTANT: this must only re-latch when a *new* instruction
    // actually lands in EX. While the current EX-resident instruction
    // is a multi-cycle op still in flight (store/load waiting on AXI,
    // or MUL/DIV busy), "result" recomputes every cycle for THAT SAME
    // instruction (e.g. a store's own rs1+imm address) -- and if this
    // register keeps re-latching during those cycles, it silently
    // overwrites the previous instruction's forwarded result with the
    // in-flight instruction's own (irrelevant, sometimes wrong) result
    // before any consumer with fw_2_ie=1 gets a chance to read it.
    // Gate on the same multi-cycle conditions HazardUnit stalls EX for.
    // ---------------------------------------------------------

        logic [DATA_WIDTH-1:0]  alu_result_fw_reg;

        always_ff @(posedge clk or negedge rst_n) begin
           if (!rst_n)
        alu_result_fw_reg <= '0;
    else if (!stall_d && !md_busy)
        alu_result_fw_reg <= result;
    // else: hold -- EX is replaying the same in-flight instruction,
    // don't let its still-settling result clobber the previously
    // forwarded value.
end

    //-----------------------------------------------------------
    // FW_1 : forwarding mux for rd_1_ie
    //-----------------------------------------------------------
     assign data_1 = (!fw_1_ie) ? rd_1_ie : alu_result_fw_reg;

    //-----------------------------------------------------------
    // FW_2 : forwarding mux for rd_2_ie
    //-----------------------------------------------------------
      assign data_2_fw2 = (!fw_2_ie) ? rd_2_ie : alu_result_fw_reg;

    //-----------------------------------------------------------
    // ALU_SRC mux : forwarded rd_2 vs sign-extended immediate
    //-----------------------------------------------------------

    assign data_2 = alu_src_ie ? imm_ex_ie : data_2_fw2;
    //-----------------------------------------------------------
    // pc_target_adder
    //-----------------------------------------------------------
    assign pc_target = pc_out_ie + imm_ex_ie;

    //-----------------------------------------------------------
    // badaddress
    // ----------------------------------------------------------
    assign bad_address = alu_result;

    //-----------------------------------------------------------
    // output for pc mux
    // ----------------------------------------------------------
    assign pc_target_o = pc_target;


    //-----------------------------------------------------------
    // PcSrcCtrlUnit
    //-----------------------------------------------------------
    PcSrcCtrlUnit #(
        .OPCODE_WIDTH (OPCODE_WIDTH),
        .PC_SRC_WIDTH (PC_SRC_WIDTH)
    ) u_pc_src_ctrl (
        .op_code_ie        (op_code_ie),
        .branch_taken      (branch_taken),
        .trap_taken        (trap_taken),
        .inst_decoder_mret (inst_decoder_mret),
        .pc_src            (pc_src)
    );


    //-----------------------------------------------------------
    // AluUnit
    //-----------------------------------------------------------
    AluUnit #(
        .WIDTH      (DATA_WIDTH),
        .CTRL_WIDTH (ALU_CTRL_WIDTH)
    ) u_alu (
        .data_1       (data_1),
        .data_2       (data_2),
        .alu_ctrl     (alu_ctrl_ie),
        .alu_result   (alu_result),
        .branch_taken (branch_taken)
    );



    //-----------------------------------------------------------
    // LsbClear (JALR target)
    //-----------------------------------------------------------
    wire jalr_misalign;
    LsbClear #(
        .WIDTH (PC_WIDTH)
    ) u_lsb_clear (
        .alu_result                    (alu_result),
        .jalr_pc                       (jalr_pc),
        .alu_op                        (alu_ctrl_ie),
        .instruction_address_misalign  (jalr_misalign)
    );

    //-----------------------------------------------------------
    // NEW: misalign check for taken BRANCH / JAL targets.
    // LsbClear only ever covered JALR -- branches and JAL never had
    // a target-alignment check, so a misaligned branch/JAL target
    // silently executed instead of trapping.
    //-----------------------------------------------------------
    wire branch_or_jal_taken = (op_code_ie == `OPCODE_JAL) ||
                                ((op_code_ie == `OPCODE_BTYPE) && branch_taken);
    wire branch_jal_misalign = branch_or_jal_taken && (pc_target[1:0] != 2'b00);

    assign inst_addr_misaligned = jalr_misalign | branch_jal_misalign;
    assign misalign_target_addr = jalr_misalign ? jalr_pc : pc_target;

    //-----------------------------------------------------------
    // DataBus_AXI4Lite
    //-----------------------------------------------------------
    DataBus_AXI4Lite #(
        .ADDR_WIDTH  (ADDR_WIDTH),
        .DATA_WIDTH  (DATA_WIDTH),
        .STATE_WIDTH (STATE_WIDTH)
    ) u_data_bus (
        .clk         (clk),
        .rst_n       (rst_n),

        .mem_r       (mem_r_ie),
        .mem_wr      (mem_wr_ie),
        .funct3      (fn_3_ie),

        .alu_result  (alu_result),
        .rd2         (data_2_fw2),

        .load_data   (load_data),
        .stall_d     (stall_d),

        .misalign_load (misalign_load),
        .misalign_store (misalign_store),

        .load_fault  (load_fault),
        .store_fault (store_fault),

        .axi_araddr  (d_axi_araddr),
        .axi_arvalid (d_axi_arvalid),
        .axi_arready (d_axi_arready),

        .axi_rdata   (d_axi_rdata),
        .axi_rresp   (d_axi_rresp),
        .axi_rvalid  (d_axi_rvalid),
        .axi_rready  (d_axi_rready),

        .axi_awaddr  (d_axi_awaddr),
        .axi_awvalid (d_axi_awvalid),
        .axi_awready (d_axi_awready),

        .axi_wdata   (d_axi_wdata),
        .axi_wstrb   (d_axi_wstrb),
        .axi_wvalid  (d_axi_wvalid),
        .axi_wready  (d_axi_wready),

        .axi_bresp   (d_axi_bresp),
        .axi_bvalid  (d_axi_bvalid),
        .axi_bready  (d_axi_bready)
    );

    //-----------------------------------------------------------
    // MulDivUnit
    //
    // NOTE: rd_1/rd_2 wired to the FORWARDED operands (data_1,
    // data_2_fw2), not the raw ID/EX register outputs (rd_1_ie,
    // rd_2_ie). Every other consumer in this stage (AluUnit,
    // DataBus_AXI4Lite) already gets the forwarded values; MulDivUnit
    // was previously wired to the raw pipeline-register inputs,
    // bypassing forwarding entirely, so a MUL/DIV instruction
    // dependent on a just-computed value (fw_1_ie/fw_2_ie asserted)
    // would compute against a stale operand.
    //-----------------------------------------------------------
    MulDivUnit #(
        .DATA_WIDTH  (DATA_WIDTH),
        .CTRL_WIDTH  (ALU_CTRL_WIDTH),
        .COUNT_WIDTH (ALU_CTRL_WIDTH)
    ) u_muldiv (
        .clk       (clk),
        .rst_n     (rst_n),
        .alu_ctrl  (alu_ctrl_ie),
        .rd_1      (data_1),
        .rd_2      (data_2_fw2),
        .md_result (md_result),
        .md_busy   (md_busy),
        .md_req    (md_req)
    );

    //-----------------------------------------------------------
    // ResultMux
    //-----------------------------------------------------------
    ResultMux #(
        .WIDTH           (DATA_WIDTH),
        .RESULT_SRC_WIDTH(RESULT_SRC_WIDTH)
    ) u_result_mux (
        .alu_result    (alu_result),
        .rd_mem        (load_data),
        .pc_next       (pc_next_ie),
        .pc_target     (pc_target),
        .imm_ex        (imm_ex_ie),
        .md_result     (md_result),
        .csr_rdata     (csr_rdata),
        .result_src_ie (result_src_ie),
        .result        (result)
    );

    assign branch_taken_o = branch_taken;

endmodule
