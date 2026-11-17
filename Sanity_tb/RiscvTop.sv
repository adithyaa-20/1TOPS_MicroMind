// =====================================================================
// RiscvTop -- packed AXI-Lite version
//
// instr_req_o/instr_resp_i and data_req_o/data_resp_i use the same
// axi_lite_req_t / axi_lite_resp_t typedefs as core_memory_subsystem
// (imported from core_memory_pkg), so this module plugs directly into
// core_memory_subsystem's commented-out step-4 ports:
//   input  axi_lite_req_t   instr_req_i,   <- RiscvTop.instr_req_o
//   output axi_lite_resp_t  instr_resp_o,  -> RiscvTop.instr_resp_i
//   input  axi_lite_req_t   data_req_i,    <- RiscvTop.data_req_o
//   output axi_lite_resp_t  data_resp_o,   -> RiscvTop.data_resp_i
//
// NOTE: o_reg_wr/o_rd/o_result/o_pc below are debug/monitor taps added
// for core_sanity_tb writeback scoreboarding. They are NOT part of the
// core_memory_subsystem integration contract above -- if RiscvTop is
// ever wired into the real SoC top, these four ports are safe to leave
// unconnected/floating on the top-level instantiation.
// =====================================================================


`include "header.vh"
`include "FetchStage.sv"
`include "IfIdRegister.v"
`include "DecodeStage.sv"
`include "IdIeRegister.v"
`include "ExecuteStage.sv"
`include "CsrUnit.v"
`include "TrapHandler.v"
`include "InstructionDecoder.v"
`include "ControlUnit.v"
`include "RegisterFile.v"
`include "ExtendUnit.v"
`include "HazardUnit.v"


module RiscvTop
  import core_memory_pkg::*;
#(
    parameter PC_WIDTH     = `PC_WIDTH,
    parameter DATA_WIDTH   = `PC_WIDTH,
    parameter PC_SRC_WIDTH = `PC_SRC_WIDTH,
    parameter WSTRB_WIDTH  = DATA_WIDTH/8,
    parameter ALU_CTRL_WIDTH = 6,
    parameter OPCODE_WIDTH = 7,
    parameter CSR_ADDR_WIDTH = 12,
    parameter RD_WIDTH = 5,
    parameter ZIMM_WIDTH = 5,
    parameter FUNC3_WIDTH = 3,
    parameter TRAP_WIDTH = 4

) (
    input  logic                     clk,
    input  logic                     rst_n,

    //-----------------------------------------------------------
    // Interrupt lines (CLINT / PLIC)
    //-----------------------------------------------------------
    input  logic                     irq_external,
    input  logic                     irq_timer,
    input  logic                     irq_software,

    //-----------------------------------------------------------
    // Instruction AXI4-Lite master (packed) -> core_memory_subsystem
    //-----------------------------------------------------------
    output axi_lite_req_t            instr_req_o,
    input  axi_lite_resp_t           instr_resp_i,

    //-----------------------------------------------------------
    // Data AXI4-Lite master (packed) -> core_memory_subsystem
    //-----------------------------------------------------------
    output axi_lite_req_t            data_req_o,
    input  axi_lite_resp_t           data_resp_i,

    //-----------------------------------------------------------
    // Writeback observation (debug/monitor taps for TB scoreboarding
    // -- not part of the core_memory_subsystem integration contract)
    //-----------------------------------------------------------
    output logic                     o_reg_wr,
    output logic [RD_WIDTH-1:0]      o_rd,
    output logic [DATA_WIDTH-1:0]    o_result,
    output logic [PC_WIDTH-1:0]      o_pc
);

    //=================================================================
    // Flattened AXI wires -- FetchStage/ExecuteStage still speak these;
    // packed at the boundary in the "AXI packing" section below.
    //=================================================================
    logic [PC_WIDTH-1:0]      i_axi_araddr;
    logic                     i_axi_arvalid;
    logic                     i_axi_arready;
    logic [DATA_WIDTH-1:0]    i_axi_rdata;
    logic [1:0]               i_axi_rresp;
    logic                     i_axi_rvalid;
    logic                     i_axi_rready;

    logic [PC_WIDTH-1:0]      d_axi_araddr;
    logic                     d_axi_arvalid;
    logic                     d_axi_arready;
    logic [DATA_WIDTH-1:0]    d_axi_rdata;
    logic [1:0]               d_axi_rresp;
    logic                     d_axi_rvalid;
    logic                     d_axi_rready;

    logic [PC_WIDTH-1:0]      d_axi_awaddr;
    logic                     d_axi_awvalid;
    logic                     d_axi_awready;
    logic [DATA_WIDTH-1:0]    d_axi_wdata;
    logic [WSTRB_WIDTH-1:0]   d_axi_wstrb;
    logic                     d_axi_wvalid;
    logic                     d_axi_wready;
    logic [1:0]               d_axi_bresp;
    logic                     d_axi_bvalid;
    logic                     d_axi_bready;

    //=================================================================
    // IF <-> IF/ID
    //=================================================================
    logic [DATA_WIDTH-1:0] instr_out_f;
    logic [PC_WIDTH-1:0]   pc_out_f;
    logic                  buffer_empty_f;
    logic                  stall_i;
    logic                  instruction_access_fault;
    logic [PC_WIDTH-1:0]   pc_next_in_f;
    logic [PC_WIDTH-1:0]   pc_current_f;

    //=================================================================
    // IF/ID -> ID
    //=================================================================
    logic [DATA_WIDTH-1:0] instr_out_id_reg;
    logic [PC_WIDTH-1:0]   pc_out_id_reg;
    logic [PC_WIDTH-1:0]   pc_next_id_reg;
    logic                  buffer_empty_id_reg;
    logic [RD_WIDTH-1:0]            instr_19_15;
    logic [RD_WIDTH-1:0]            instr_24_20;

    //=================================================================
    // ID (combinational decode outputs)
    //=================================================================
    logic         illegal_inst, ecall, ebreak;
    logic [CSR_ADDR_WIDTH-1:0]  csr_addr;
    logic [DATA_WIDTH-1:0] csr_rdata_ie;     // NEW
    logic [FUNC3_WIDTH-1:0]   funct3;
    logic [ZIMM_WIDTH-1:0]   zimm;
    logic         csr_imm_sel, csr_enable, mret;
    logic         use_rs1, use_rs2;

    logic [RD_WIDTH-1:0]   rd_id;
    logic [OPCODE_WIDTH-1:0]   op_code_id;
    logic [FUNC3_WIDTH-1:0]   fn_3_id;
    logic [FUNC3_WIDTH-1:0]   result_src_id;
    logic         mem_wr_id, mem_r_id;
    logic [ALU_CTRL_WIDTH-1:0]   alu_ctrl_id;
    logic         alu_src_id, reg_wr_id;
    logic [DATA_WIDTH-1:0]  rd_1_id, rd_2_id, imm_ex_id;

    //=================================================================
    // ID/EX pipeline register outputs
    //=================================================================
    logic [OPCODE_WIDTH-1:0]  op_code_ie;
    logic [FUNC3_WIDTH-1:0]  fn_3_ie;
    logic [FUNC3_WIDTH-1:0]  result_src_ie;
    logic        mem_wr_ie, mem_r_ie;
    logic [ALU_CTRL_WIDTH-1:0]  alu_ctrl_ie;
    logic        alu_src_ie, reg_wr_ie;
    logic        reg_wr_commit;
    logic [DATA_WIDTH-1:0] rd_1_ie, rd_2_ie;
    logic [RD_WIDTH-1:0]  rd_ie;
    logic [PC_WIDTH-1:0] pc_out_ie, pc_next_ie;
    logic [DATA_WIDTH-1:0]          imm_ex_ie;

    // NEW: latched CSR address/enable of the instruction currently in IE.
    // These come from IdIeRegister and feed the HazardUnit's
    // CSR-address write-after-write / read-after-write hazard check.
    // IdIeRegister.v must latch csr_addr_id/csr_enable_id -> these two
    // fields (respecting the same flush/stall behavior as its other
    // IE-stage fields) if it doesn't already.
    logic [CSR_ADDR_WIDTH-1:0] csr_addr_ie_haz;
    logic                      csr_enable_ie_haz;

    //=================================================================
    // EX outputs
    //=================================================================
    logic [PC_SRC_WIDTH-1:0] pc_src;
    logic [PC_WIDTH-1:0]     pc_target_o;
    logic [PC_WIDTH-1:0]     jalr_pc;
    logic                    inst_addr_misaligned;
    // FIX: misaligned jump/branch target address from ExecuteStage; fed to
    // TrapHandler (.jalr_pc port) so mtval = the misaligned target for
    // branch/jal/jalr instead of 0.
    logic [PC_WIDTH-1:0]     misalign_target_addr;
    logic [DATA_WIDTH-1:0]   load_data;
    logic                    stall_d;
    logic                    load_fault, store_fault;
    logic                    md_busy, branch_taken_o, md_req;
    logic [DATA_WIDTH-1:0]   result;
    logic [DATA_WIDTH-1:0]   bad_address;
    logic                    misalign_load;
    logic                    misalign_store;

    //=================================================================
    // Hazard unit outputs
    //=================================================================
    logic pc_freeze;
    logic if_id_flush, if_id_stall;
    logic id_ie_flush, id_ie_stall;
    logic flush_i, flush_buffer;
    logic fw_1, fw_2;
      logic fw_1_ie, fw_2_ie;
    //=================================================================
    // CSR / Trap
    //=================================================================
    logic [DATA_WIDTH-1:0] mie_bits;
    logic                  global_mie;
    logic [DATA_WIDTH-1:0] csr_rdata;
    logic [DATA_WIDTH-1:0] mret_pc, trap_pc;

    logic        trap_flush, trap_taken;
    // ie_trap: high only when the trap belongs to the instruction in IE.
    // Feeds IdIeRegister's trap_taken port so an OLDER instruction in IE still
    // commits its register write when a YOUNGER ID/IF-stage instruction traps
    // (ecall, ebreak, illegal_inst, instruction access fault).
    logic        ie_trap;
    logic        exception_taken;
    logic [TRAP_WIDTH-1:0]  exception_code;
    logic        interrupt_taken;
    logic [TRAP_WIDTH-1:0]  interrupt_code;
    logic [DATA_WIDTH-1:0] pc_location;
    logic [DATA_WIDTH-1:0] mtval_data;

    //=================================================================
    // FetchStage
    //=================================================================
    FetchStage #(
        .ADDR_WIDTH (PC_WIDTH),
        .DATA_WIDTH (DATA_WIDTH),
        .PC_SRC_W   (PC_SRC_WIDTH)
    ) u_fetch_stage (
        .clk         (clk),
        .rst_n       (rst_n),

        .pc_src      (pc_src),
        .pc_freeze   (pc_freeze),

        .pc_target   (pc_target_o),
        .jalr_pc     (jalr_pc),
        .mret_pc     (mret_pc),
        .trap_pc     (trap_pc),

        .if_id_stall (if_id_stall),

        .instr_out   (instr_out_f),
        .pc_out      (pc_out_f),

        .buffer_empty (buffer_empty_f),
        .buffer_full  (),                 // unused at top level (used inside FetchStage by Pc)

        .flush_i      (flush_i),
        .flush_buffer (flush_buffer),
        .i_axi_araddr (i_axi_araddr),
        .i_axi_arvalid(i_axi_arvalid),
        .i_axi_arready(i_axi_arready),

        .i_axi_rdata  (i_axi_rdata),
        .i_axi_rresp  (i_axi_rresp),
        .i_axi_rvalid (i_axi_rvalid),
        .i_axi_rready (i_axi_rready),

        .stall_i      (stall_i),
        .instruction_access_fault (instruction_access_fault),

        .pc_next_in  (pc_next_in_f),
        .pc_current  (pc_current_f)
    );

    //=================================================================
    // IfIdRegister
    //=================================================================
    IfIdRegister #(
        .INSTR_W (DATA_WIDTH),
        .PC_W    (PC_WIDTH)
    ) u_if_id_reg (
        .instr_out_in    (instr_out_f),
        .pc_out_in       (pc_out_f),
        .pc_next_in      (pc_next_in_f),
        .buffer_empty_in (buffer_empty_f),
        .rst_n           (rst_n),
        .clk             (clk),
        .if_id_flush_mux (if_id_flush),
        .if_id_stall     (if_id_stall),

        .instr_out       (instr_out_id_reg),
        .pc_out          (pc_out_id_reg),
        .pc_next         (pc_next_id_reg),
        .buffer_empty    (buffer_empty_id_reg),
        .instr_19_15     (instr_19_15),
        .instr_24_20     (instr_24_20)
    );

    //=================================================================
    // DecodeStage
    //=================================================================
    DecodeStage u_decode_stage (
        .instr_out   (instr_out_id_reg),

        .result_ex   (result),

        .clk         (clk),
        .rst_n       (rst_n),

        .reg_wr_ie   (reg_wr_ie),
        .reg_wr_commit (reg_wr_commit),   // NEW
        .rd_ie       (rd_ie),

        .illegal_inst (illegal_inst),
        .ecall        (ecall),
        .ebreak       (ebreak),

        .csr_addr    (csr_addr),
        .funct3      (funct3),
        .zimm        (zimm),
        .csr_imm_sel (csr_imm_sel),
        .csr_enable  (csr_enable),
        .mret        (mret),

        .use_rs1     (use_rs1),
        .use_rs2     (use_rs2),

        .rd_id         (rd_id),
        .op_code_id    (op_code_id),
        .fn_3_id       (fn_3_id),
        .result_src_id (result_src_id),
        .mem_wr_id     (mem_wr_id),
        .mem_r_id      (mem_r_id),
        .alu_ctrl_id   (alu_ctrl_id),
        .alu_src_id    (alu_src_id),
        .reg_wr_id     (reg_wr_id),
        .rd_1_id       (rd_1_id),
        .rd_2_id       (rd_2_id),
        .imm_ex_id     (imm_ex_id)
    );

    //=================================================================
    // HazardUnit
    //=================================================================
    HazardUnit #(
        .REG_ADDR_WIDTH (5),
        .PC_SRC_WIDTH   (PC_SRC_WIDTH)
    ) u_hazard_unit (
        .inst_19_15    (instr_19_15),
        .inst_24_20    (instr_24_20),
        .rd_ie         (rd_ie),
        .stall_i       (stall_i),
        .stall_d       (stall_d),
        .reg_wr        (reg_wr_ie),
        .mem_r         (mem_r_ie),
        .buffer_empty  (buffer_empty_f),
        .use_rs1       (use_rs1),
        .use_rs2       (use_rs2),
        .md_busy       (md_busy),
        .md_req        (md_req),      // NEW
        .branch_taken  (branch_taken_o),
        .trap_flush    (trap_flush),
        .pc_src        (pc_src),
        .csr_enable    (csr_enable),
        .csr_imm_sel   (csr_imm_sel),

        // NEW: CSR-address write->read hazard inputs
        .csr_addr_id   (csr_addr),           // ID-stage CSR address (inst[31:20])
        .csr_addr_ie   (csr_addr_ie_haz),     // IE-stage CSR address, latched
        .csr_enable_ie (csr_enable_ie_haz),   // IE-stage CSR write enable, latched

        .pc_freeze     (pc_freeze),
        .if_id_flush   (if_id_flush),
        .if_id_stall   (if_id_stall),
        .id_ie_flush   (id_ie_flush),
        .id_ie_stall   (id_ie_stall),
        .flush_i       (flush_i),
        .flush_buffer  (flush_buffer),
        .fw_1          (fw_1),
        .fw_2          (fw_2)

    );

    //=================================================================
    // IdIeRegister
    //=================================================================
    // NOTE: csr_addr_id/csr_enable/csr_addr_ie_haz/csr_enable_ie_haz below
    // are the new fields this fix requires. If IdIeRegister.v does not yet
    // have csr_addr_id_in/csr_enable_id_in inputs and csr_addr_ie/
    // csr_enable_ie outputs, add them there (latched every cycle, flushed
    // by id_ie_flush and held by id_ie_stall exactly like the module's
    // other IE-stage fields) before this instantiation will elaborate.
    //
    // trap_taken (NEW) is wired in below so IdIeRegister can suppress
    // reg_wr_commit on the same cycle a trap is taken -- see
    // IdIeRegister.v for why (precise-exception requirement, fixes
    // misalign1-jalr-01). trap_taken is driven by u_trap_handler further
    // down this file; instantiation order doesn't matter, only the net.
    IdIeRegister #(
        .OP_CODE_W    (7),
        .FN_3_W       (3),
        .RESULT_SRC_W (3),
        .ALU_CTRL_W   (6),
        .DATA_W       (32),
        .RD_W         (5)
    ) u_id_ie_reg (
        .op_code_id    (op_code_id),
        .fn_3_id       (fn_3_id),
        .result_src_id (result_src_id),
        .mem_wr_id     (mem_wr_id),
        .mem_r_id      (mem_r_id),
        .alu_ctrl_id   (alu_ctrl_id),
        .alu_src_id    (alu_src_id),
        .reg_wr_id     (reg_wr_id),
        .rd_1_id       (rd_1_id),
        .rd_2_id       (rd_2_id),
        .rd_id         (rd_id),
        .csr_rdata_id  (csr_rdata),
        .pc_out_id     (pc_out_id_reg),

        // NEW: forward ID-stage CSR address/enable into IE for the
        // HazardUnit's CSR-address hazard check.
        .csr_addr_id_in   (csr_addr),
        .csr_enable_id_in (csr_enable),

        .imm_ex_id     (imm_ex_id),
        .pc_next_id    (pc_next_id_reg),
        .fw_1_id       (fw_1),            // NEW
        .fw_2_id       (fw_2),            // NEW
        .clk           (clk),
        .rst_n         (rst_n),
        .id_ie_flush   (id_ie_flush),
        .id_ie_stall   (id_ie_stall),
        .trap_taken    (ie_trap),         // FIX: was (trap_taken) -- suppress commit only for IE-stage traps
        .op_code_ie    (op_code_ie),
        .fn_3_ie       (fn_3_ie),
        .result_src_ie (result_src_ie),
        .mem_wr_ie     (mem_wr_ie),
        .mem_r_ie      (mem_r_ie),
        .alu_ctrl_ie   (alu_ctrl_ie),
        .alu_src_ie    (alu_src_ie),

        .reg_wr_ie     (reg_wr_ie),
        .reg_wr_commit (reg_wr_commit),   // NEW
        .rd_1_ie       (rd_1_ie),
        .rd_2_ie       (rd_2_ie),
        .rd_ie         (rd_ie),
        .csr_rdata_ie  (csr_rdata_ie),
        .pc_out_ie     (pc_out_ie),
        .imm_ex_ie     (imm_ex_ie),
        .pc_next_ie    (pc_next_ie),
        .fw_1_ie       (fw_1_ie),         // NEW
        .fw_2_ie       (fw_2_ie),         // NEW

        // NEW: latched CSR address/enable for the instruction now in IE
        .csr_addr_ie   (csr_addr_ie_haz),
        .csr_enable_ie (csr_enable_ie_haz)
    );

    //=================================================================
    // ExecuteStage
    //=================================================================
    ExecuteStage #(
        .DATA_WIDTH       (DATA_WIDTH),
        .ADDR_WIDTH       (PC_WIDTH),
        .PC_WIDTH         (PC_WIDTH),
        .PC_SRC_WIDTH     (PC_SRC_WIDTH),
        .WSTRB_WIDTH      (WSTRB_WIDTH)
    ) u_execute_stage (
        .clk   (clk),
        .rst_n (rst_n),

        .op_code_ie     (op_code_ie),
        .fn_3_ie        (fn_3_ie),
        .mem_wr_ie      (mem_wr_ie),
        .mem_r_ie       (mem_r_ie),
        .alu_src_ie     (alu_src_ie),
        .alu_ctrl_ie    (alu_ctrl_ie),
        .result_src_ie  (result_src_ie),
        .rd_1_ie        (rd_1_ie),
        .rd_2_ie        (rd_2_ie),
        .pc_out_ie      (pc_out_ie),
        .imm_ex_ie      (imm_ex_ie),
        .pc_next_ie     (pc_next_ie),

        .inst_decoder_mret (mret),
        .trap_taken        (trap_taken),

        .fw_1_ie (fw_1_ie),
        .fw_2_ie (fw_2_ie),
        .csr_rdata (csr_rdata_ie),

        .d_axi_araddr  (d_axi_araddr),
        .d_axi_arvalid (d_axi_arvalid),
        .d_axi_arready (d_axi_arready),

        .d_axi_rdata   (d_axi_rdata),
        .d_axi_rresp   (d_axi_rresp),
        .d_axi_rvalid  (d_axi_rvalid),
        .d_axi_rready  (d_axi_rready),

        .d_axi_awaddr  (d_axi_awaddr),
        .d_axi_awvalid (d_axi_awvalid),
        .d_axi_awready (d_axi_awready),

        .d_axi_wdata   (d_axi_wdata),
        .d_axi_wstrb   (d_axi_wstrb),
        .d_axi_wvalid  (d_axi_wvalid),
        .d_axi_wready  (d_axi_wready),

        .d_axi_bresp   (d_axi_bresp),
        .d_axi_bvalid  (d_axi_bvalid),
        .d_axi_bready  (d_axi_bready),

        .pc_src               (pc_src),
        .pc_target_o          (pc_target_o),
        .jalr_pc              (jalr_pc),
        .inst_addr_misaligned (inst_addr_misaligned),
        .misalign_target_addr (misalign_target_addr),   // FIX: was () -- now feeds TrapHandler mtval
        .load_data            (load_data),
        .stall_d              (stall_d),
        .load_fault           (load_fault),
        .store_fault          (store_fault),
        .md_busy              (md_busy),
        .md_req               (md_req),      // NEW
        .branch_taken_o       (branch_taken_o),
        .result               (result),
        .bad_address          (bad_address),
        .misalign_load        (misalign_load),
        .misalign_store       (misalign_store)
    );

    //=================================================================
    // CsrUnit
    //=================================================================
    wire csr_enable_commit = csr_enable & ~if_id_stall;

    // Instruction-retire pulse for minstret/minstreth: high for one cycle
    // when a real (non-bubble) instruction leaves the IE stage and is not
    // being held by a stall.
    wire instret_commit = (op_code_ie != `OPCODE_DEFAULT) && !id_ie_stall;

    CsrUnit #(
        .DATA_WIDTH (DATA_WIDTH),
        .REG_ADDR_W (5)
    ) u_csr_unit (
        .clk   (clk),
        .rst_n (rst_n),

        .irq_software (irq_software),
        .irq_external (irq_external),
        .irq_timer    (irq_timer),

        .csr_enable  (csr_enable_commit),
        .csr_addr    (csr_addr),
        .funct3      (funct3),
        .mret        (mret),

        .rd_1        (rd_1_id),
        .zimm        (zimm),
        .csr_imm_sel (csr_imm_sel),

        .exception_taken (exception_taken),
        .exception_code  (exception_code),
        .interrupt_taken (interrupt_taken),
        .interrupt_code  (interrupt_code),
        .pc_location     (pc_location),
        .mtval_data      (mtval_data),

        .instret_commit  (instret_commit),   // NEW

        .mie_bits   (mie_bits),
        .global_mie (global_mie),
        .csr_rdata  (csr_rdata),
        .mret_pc    (mret_pc),
        .trap_pc    (trap_pc)
    );

    //=================================================================
    // TrapHandler
    //=================================================================
    TrapHandler #(
        .DATA_WIDTH (DATA_WIDTH)
    ) u_trap_handler (
        .illegal_inst  (illegal_inst),
        .misalign_load  (misalign_load),
        .misalign_store (misalign_store),
        .load_fault    (load_fault),
        .store_fault   (store_fault),
        .instruction_access_fault (instruction_access_fault),
        .if_id_pc_out  (pc_out_id_reg),
        .id_ex_pc_out  (pc_out_ie),
        .current_pc    (pc_current_f),
        .jalr_pc       (misalign_target_addr),   // FIX: was (jalr_pc); TrapHandler uses this only for mtval of instruction-address-misaligned
        .ecall         (ecall),
        .ebreak        (ebreak),
        .irq_external  (irq_external),
        .irq_timer     (irq_timer),
        .irq_software  (irq_software),
        .inst_out      (instr_out_id_reg),
        .global_mie    (global_mie),
        .bad_address   (bad_address),
        .instruction_address_misalign (inst_addr_misaligned),
        .mie_bits      (mie_bits),

        .trap_flush      (trap_flush),
        .trap_taken      (trap_taken),
        .ie_trap         (ie_trap),
        .exception_taken (exception_taken),
        .exception_code  (exception_code),
        .interrupt_taken (interrupt_taken),
        .interrupt_code  (interrupt_code),
        .pc_location     (pc_location),
        .mtval_data      (mtval_data)
    );
    //debug module
    always @(negedge clk) begin
    if ($time >= 1300000 && $time <= 1470000) begin
        $display("[DBG_TRAP] t=%0t op_code_ie=%h pc_out_ie=%h inst_addr_misaligned=%b trap_taken=%b trap_flush=%b pc_src=%b pc_freeze=%b pc_current=%h stall_i=%b",
            $time, op_code_ie, pc_out_ie, inst_addr_misaligned, trap_taken, trap_flush,
            pc_src, pc_freeze, pc_current_f, stall_i);
    end
end

    //=================================================================
    // AXI packing -- flattened FetchStage/ExecuteStage signals <->
    // axi_lite_req_t / axi_lite_resp_t at the RiscvTop boundary.
    // This is the ONLY section that needs to change if
    // core_memory_pkg's struct field names differ from the
    // AXI_LITE_TYPEDEF_ALL convention assumed here.
    //=================================================================

    // ---------------- Instruction bus (read-only) ------------------
    always_comb begin
        instr_req_o        = '0;              // AW/W/B tied off (no writes)
        instr_req_o.ar.addr = i_axi_araddr;
        instr_req_o.ar_valid = i_axi_arvalid;
        instr_req_o.r_ready  = i_axi_rready;
    end

    assign i_axi_arready = instr_resp_i.ar_ready;
    assign i_axi_rdata   = instr_resp_i.r.data;
    assign i_axi_rresp   = instr_resp_i.r.resp;
    assign i_axi_rvalid  = instr_resp_i.r_valid;

    // ---------------- Data bus (read + write) -----------------------
    always_comb begin
        data_req_o           = '0;
        data_req_o.ar.addr   = d_axi_araddr;
        data_req_o.ar_valid  = d_axi_arvalid;
        data_req_o.r_ready   = d_axi_rready;

        data_req_o.aw.addr   = d_axi_awaddr;
        data_req_o.aw_valid  = d_axi_awvalid;

        data_req_o.w.data    = d_axi_wdata;
        data_req_o.w.strb    = d_axi_wstrb;
        data_req_o.w_valid   = d_axi_wvalid;

        data_req_o.b_ready   = d_axi_bready;
    end

    assign d_axi_arready = data_resp_i.ar_ready;
    assign d_axi_rdata   = data_resp_i.r.data;
    assign d_axi_rresp   = data_resp_i.r.resp;
    assign d_axi_rvalid  = data_resp_i.r_valid;

    assign d_axi_awready = data_resp_i.aw_ready;
    assign d_axi_wready  = data_resp_i.w_ready;

    assign d_axi_bresp   = data_resp_i.b.resp;
    assign d_axi_bvalid  = data_resp_i.b_valid;

    //=================================================================
    // Writeback observation taps (debug/monitor outputs for TB)
    //=================================================================
    assign o_reg_wr = reg_wr_commit;
    assign o_rd     = rd_ie;
    assign o_result  = result;
    assign o_pc      = pc_out_ie;

endmodule
