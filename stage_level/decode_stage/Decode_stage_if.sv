//==========================================================================
// decode_stage_if.sv
// Stage-boundary interface. Mirrors DecodeStage's own top-level ports —
// NOT internal signals of InstructionDecoder/ControlUnit/RegisterFile/
// ExtendUnit (those keep their own existing block-level interfaces).
//==========================================================================
interface decode_stage_if (input logic clk, input logic rst_n);

    // ---------------------------------------------------------------
    // Driven INTO DecodeStage (stage inputs)
    // ---------------------------------------------------------------
    logic [31:0] instr_out;     // from IfIdRegister (IF -> ID)
    logic [31:0] result_ex;     // from EX-stage ResultMux (WB bypass)
    logic        reg_wr_ie;     // from IdIeRegister (writeback control, HELD across stalls)
    logic        reg_wr_commit; // NEW: qualified one-shot commit pulse (reg_wr_ie & ~id_ie_stall)
    logic [4:0]  rd_ie;         // from IdIeRegister (writeback address)

    // ---------------------------------------------------------------
    // Observed FROM DecodeStage (stage outputs)
    // ---------------------------------------------------------------
    // -> TrapHandler
    logic        illegal_inst;
    logic        ecall;
    logic        ebreak;

    // -> CsrUnit
    logic [11:0] csr_addr;
    logic [2:0]  funct3;
    logic [4:0]  zimm;
    logic        csr_imm_sel;
    logic        csr_enable;
    logic        mret;

    // -> HazardUnit
    logic        use_rs1;
    logic        use_rs2;

    // -> IdIeRegister (ID -> EX)
    logic [4:0]  rd_id;
    logic [6:0]  op_code_id;
    logic [2:0]  fn_3_id;
    logic [2:0]  result_src_id;
    logic        mem_wr_id;
    logic        mem_r_id;
    logic [5:0]  alu_ctrl_id;
    logic        alu_src_id;
    logic        reg_wr_id;
    logic [31:0] rd_1_id;
    logic [31:0] rd_2_id;
    logic [31:0] imm_ex_id;

    // ---------------------------------------------------------------
    // Clocking block for the active driver (synchronous drive of inputs)
    // ---------------------------------------------------------------
    clocking drv_cb @(posedge clk);
        output instr_out, result_ex, reg_wr_ie, reg_wr_commit, rd_ie;
    endclocking

    // ---------------------------------------------------------------
    // Clocking block for the passive monitor (sample everything)
    // ---------------------------------------------------------------
    clocking mon_cb @(posedge clk);
        input instr_out, result_ex, reg_wr_ie, reg_wr_commit, rd_ie;
        input illegal_inst, ecall, ebreak;
        input csr_addr, funct3, zimm, csr_imm_sel, csr_enable, mret;
        input use_rs1, use_rs2;
        input rd_id, op_code_id, fn_3_id, result_src_id, mem_wr_id, mem_r_id;
        input alu_ctrl_id, alu_src_id, reg_wr_id, rd_1_id, rd_2_id, imm_ex_id;
    endclocking

    modport DRIVER (clocking drv_cb, input clk, input rst_n);
    modport MONITOR (clocking mon_cb, input clk, input rst_n);

endinterface : decode_stage_if
