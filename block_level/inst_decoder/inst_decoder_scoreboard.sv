`ifndef INST_DECODER_SCOREBOARD_SV
`define INST_DECODER_SCOREBOARD_SV
 
// ============================================================
// FILE    : inst_decoder_scoreboard.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level scoreboard for inst_decoder
//           Extends riscv_base_scoreboard — inherits ap_imp,
//           txQ, run_phase queue loop, and report_phase.
//
//   Overrides:
//     golden_model()  — computes all exp_* fields in tx,
//                       returns 0 (actual always 0 from mon)
//     check_result()  — field-by-field comparison for all
//                       13 DUT output signals
//
// GOLDEN MODEL mirrors inst_decoder RTL always@(*) exactly:
//   stall_id=1  → all outputs = 0
//   else branch on op_code:
//     R-Type  (0x33): fn3 fn7 rs1 rs2 rd
//     I-ALU   (0x13): fn3 rs1 rd imm[11:0]=inst[31:20]
//     I-Load  (0x03): same as I-ALU
//     S-Type  (0x23): fn3 rs1 rs2 imm={inst[31:25],inst[11:7]}
//     B-Type  (0x63): fn3 rs1 rs2 imm={inst[31],inst[7],inst[30:25],inst[11:8]}
//     LUI     (0x37): rd imm=inst[31:12]
//     JAL     (0x6F): rd imm={inst[31],inst[19:12],inst[20],inst[30:21]}
//     SYSTEM  (0x73): ecall/ebreak/mret/csr_enable per funct12
//     default       : illegal_inst=1
// ============================================================
 
class inst_decoder_scoreboard extends riscv_base_scoreboard #(inst_decoder_seq_item);
 
    `uvm_component_utils(inst_decoder_scoreboard)
 
    function new(string name = "inst_decoder_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    // ===========================================================
    //  GOLDEN MODEL — mirrors RTL always@(*) block exactly
    //  Computes all exp_* fields in tx.
    //  Returns 32'h0 always (check_result is overridden below).
    // ===========================================================
    virtual function bit [`DATA_WIDTH-1:0] golden_model(
            inst_decoder_seq_item tx);
 
        // ── Default all outputs to 0 — matches RTL defaults ───
        tx.exp_op_code      = 7'h0;
        tx.exp_fn_3         = 3'h0;
        tx.exp_fn_7         = 7'h0;
        tx.exp_rs_1         = 5'h0;
        tx.exp_rs_2         = 5'h0;
        tx.exp_rd           = 5'h0;
        tx.exp_imm          = 32'h0;
        tx.exp_illegal_inst = 1'b0;
        tx.exp_ecall        = 1'b0;
        tx.exp_ebreak       = 1'b0;
        tx.exp_csr_enable   = 1'b0;
        tx.exp_mret         = 1'b0;
 
        // ── stall_id=1 → all outputs stay 0 ──────────────────
        if (!tx.stall_id) begin
 
            tx.exp_op_code = tx.instr[6:0];
 
            case (tx.exp_op_code)
 
                // ── R-Type ────────────────────────────────────
                `OPC_R_TYPE: begin
                    tx.exp_fn_3 = tx.instr[14:12];
                    tx.exp_fn_7 = tx.instr[31:25];
                    tx.exp_rs_1 = tx.instr[19:15];
                    tx.exp_rs_2 = tx.instr[24:20];
                    tx.exp_rd   = tx.instr[11:7];
                end
 
                // ── I-Type ALU + I-Type Load (same branch) ────
                `OPC_I_ARITH,
                `OPC_LOAD: begin
                    tx.exp_fn_3 = tx.instr[14:12];
                    tx.exp_rs_1 = tx.instr[19:15];
                    tx.exp_imm  = tx.instr[31:20];  // zero-extended 12→32
                    tx.exp_rd   = tx.instr[11:7];
                end
 
                // ── S-Type ────────────────────────────────────
                `OPC_STORE: begin
                    tx.exp_fn_3 = tx.instr[14:12];
                    tx.exp_rs_1 = tx.instr[19:15];
                    tx.exp_imm  = {tx.instr[31:25], tx.instr[11:7]};
                    tx.exp_rs_2 = tx.instr[24:20];
                end
 
                // ── B-Type ────────────────────────────────────
                `OPC_BRANCH: begin
                    tx.exp_fn_3 = tx.instr[14:12];
                    tx.exp_rs_1 = tx.instr[19:15];
                    tx.exp_imm  = {tx.instr[31], tx.instr[7],
                                   tx.instr[30:25], tx.instr[11:8]};
                    tx.exp_rs_2 = tx.instr[24:20];
                end
 
                // ── U-Type LUI ────────────────────────────────
                `OPC_LUI: begin
                    tx.exp_imm = tx.instr[31:12];   // zero-extended 20→32
                    tx.exp_rd  = tx.instr[11:7];
                end
 
                // ── J-Type JAL ────────────────────────────────
                `OPC_JAL: begin
                    tx.exp_imm = {tx.instr[31], tx.instr[19:12],
                                  tx.instr[20], tx.instr[30:21]};
                    tx.exp_rd  = tx.instr[11:7];
                end
 
                // ── SYSTEM ────────────────────────────────────
                `OPC_SYSTEM: begin
                    if      (tx.instr[31:20] == 12'b000000000000)
                        tx.exp_ecall      = 1'b1;
                    else if (tx.instr[31:20] == 12'b000000000001)
                        tx.exp_ebreak     = 1'b1;
                    else if (tx.instr[31:20] == 12'b001100000010)
                        tx.exp_mret       = 1'b1;
                    else if (tx.instr[14:12] != 3'b000)
                        tx.exp_csr_enable = 1'b1;
                    // else: unknown funct12 + funct3=0 → all flags=0
                end
 
                // ── Default: illegal instruction ──────────────
                default: begin
                    tx.exp_illegal_inst = 1'b1;
                end
 
            endcase
        end // if (!stall_id)
 
        return 32'h0;   // check_result overridden — return value unused
 
    endfunction
 
    // ===========================================================
    //  CHECK_RESULT — field-by-field comparison
    //  Overrides base check_result() to handle 13 output signals
    // ===========================================================
    virtual function void check_result(inst_decoder_seq_item tx);
        int unsigned mismatch_count;
        mismatch_count = 0;
        total_count++;
 
        // Helper macro to check each field
        `define CHK_FIELD(FIELD_STR, DEC, EXP) \
            if (DEC !== EXP) begin \
                `uvm_error("DEC_SBD", \
                     $sformatf("FAIL tx#%0d inst=0x%08h stall=%0b | %s got=0x%0h exp=0x%0h", \
                      tx.trans_id, tx.instr, tx.stall_id, FIELD_STR, DEC, EXP)) \
                mismatch_count++; \
            end
 
        `CHK_FIELD(op_code,      tx.dec_op_code,      tx.exp_op_code)
        `CHK_FIELD(fn_3,         tx.dec_fn_3,         tx.exp_fn_3)
        `CHK_FIELD(fn_7,         tx.dec_fn_7,         tx.exp_fn_7)
        `CHK_FIELD(rs_1,         tx.dec_rs_1,         tx.exp_rs_1)
        `CHK_FIELD(rs_2,         tx.dec_rs_2,         tx.exp_rs_2)
        `CHK_FIELD(rd,           tx.dec_rd,           tx.exp_rd)
        `CHK_FIELD(imm,          tx.dec_imm,          tx.exp_imm)
        `CHK_FIELD(illegal_inst, tx.dec_illegal_inst, tx.exp_illegal_inst)
        `CHK_FIELD(ecall,        tx.dec_ecall,        tx.exp_ecall)
        `CHK_FIELD(ebreak,       tx.dec_ebreak,       tx.exp_ebreak)
        `CHK_FIELD(csr_enable,   tx.dec_csr_enable,   tx.exp_csr_enable)
        `CHK_FIELD(mret,         tx.dec_mret,         tx.exp_mret)
 
        `undef CHK_FIELD
 
        if (mismatch_count == 0) begin
            pass_count++;
            tx.pass = 1;
            `uvm_info("DEC_SBD",
                $sformatf("PASS tx#%0d inst=0x%08h stall=%0b op=0x%02h",
                          tx.trans_id, tx.instr, tx.stall_id, tx.dec_op_code),
                UVM_HIGH)
        end else begin
            fail_count++;
            tx.pass = 0;
        end
 
    endfunction
 
endclass : inst_decoder_scoreboard
 
`endif // INST_DECODER_SCOREBOARD_SV
