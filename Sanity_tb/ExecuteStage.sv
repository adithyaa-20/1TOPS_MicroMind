//=====================================================================
// ExecuteStage
//
// Instantiates the EX-stage datapath:
//   - PcSrcCtrlUnit   : next-PC source selection
//   - AluUnit         : ALU / branch comparator
//   - LsbClear        : JALR target LSB clear + misalign check
//   - DataBus_AXI4Lite: AXI4-Lite load/store bridge
//   - MulDivUnit      : multi-cycle M-extension unit
//   - ResultMux       : final EX-stage result select
//
// Plus the glue logic shown in the block diagram:
//   - FW_1 / FW_2     : 2-source forwarding muxes for rd_1_ie/rd_2_ie
//   - ALU_SRC mux     : selects immediate vs forwarded rd_2 for data_2
//   - pc_target_adder : pc_out_ie + imm_ex_ie
//
//=====================================================================

`include "header.vh"
`include "PcSrcCtrlUnit.v"
`include "AluUnit.v"
`include "DataBus_AXI4Lite.v"
`include "LsbClear.v"
`include "ResultMux.v"
`include "MulDivUnit.v"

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
    input  logic    fw_1,
    input  logic    fw_2,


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
    output logic [DATA_WIDTH-1:0]       load_data,
    output logic                        stall_d,
    output logic                        load_fault,
    output logic                        store_fault,
    output logic                        md_busy,branch_taken_o,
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

    //----------------------------------------------------------
    // Registered copy of alu_result, one cycle delayed.
    // Breaks the FW_1/FW_2 -> ALU comb loop.
    // ---------------------------------------------------------
    logic [DATA_WIDTH-1:0] alu_result_fw_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            alu_result_fw_reg <= '0;
        else
            alu_result_fw_reg <= alu_result;
    end

    //-----------------------------------------------------------
    // FW_1 : forwarding mux for rd_1_ie
    //-----------------------------------------------------------
    assign data_1 = fw_1 ? rd_1_ie : alu_result_fw_reg;
 
    //-----------------------------------------------------------
    // FW_2 : forwarding mux for rd_2_ie
    //-----------------------------------------------------------
    assign data_2_fw2 = fw_2 ? rd_2_ie : alu_result_fw_reg;
 
    //-----------------------------------------------------------
    // ALU_SRC mux : forwarded rd_2 vs sign-extended immediate
    //-----------------------------------------------------------
    assign data_2 = alu_src_ie ? data_2_fw2 : imm_ex_ie;
 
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
        .branch_taken (branch_taken),
	.misalign_load (misalign_load),
	.misalign_store (misalign_store)
    );

   

    //-----------------------------------------------------------
    // LsbClear (JALR target)
    //-----------------------------------------------------------
    LsbClear #(
        .WIDTH (PC_WIDTH)
    ) u_lsb_clear (
        .alu_result                    (alu_result),
        .jalr_pc                       (jalr_pc),
        .instruction_address_misalign  (inst_addr_misaligned)
    );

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
        .rd2         (rd_2_ie),

        .load_data   (load_data),
        .stall_d     (stall_d),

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
    //-----------------------------------------------------------
    MulDivUnit #(
        .DATA_WIDTH  (DATA_WIDTH),
        .CTRL_WIDTH  (ALU_CTRL_WIDTH),
        .COUNT_WIDTH (ALU_CTRL_WIDTH)
    ) u_muldiv (
        .clk       (clk),
        .rst_n     (rst_n),
        .alu_ctrl  (alu_ctrl_ie),
        .rd_1      (rd_1_ie),
        .rd_2      (rd_2_ie),
        .md_result (md_result),
        .md_busy   (md_busy)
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
