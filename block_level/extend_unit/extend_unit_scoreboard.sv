`ifndef EXTEND_UNIT_SCOREBOARD_SV
`define EXTEND_UNIT_SCOREBOARD_SV

// ============================================================
// FILE    : extend_unit_scoreboard.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level scoreboard for the extend_unit
//           Extends riscv_base_scoreboard — inherits ap_imp,
//           the txQ, run_phase queue-drain loop, check_result()
//           pass/fail counters, and the report_phase summary.
//
//   Overrides:
//     golden_model() — bit-accurate mirror of all 7 RTL cases
//     check_result() — adds detailed PASS/FAIL display
//
// REFERENCE MODEL — matches extend_unit RTL case statement:
//   I_TYPE  : {{20{imm[31]}}, imm[31:20]}
//   S_TYPE  : {{20{imm[31]}}, imm[31:25], imm[11:7]}
//   B_TYPE  : {{20{imm[31]}}, imm[7], imm[30:25], imm[11:8], 1'b0}
//   U_LUI   : {imm[31:12], 12'b0}
//   U_AUIPC : {imm[31:12], 12'b0}
//   J_TYPE  : {{12{imm[31]}}, imm[19:12], imm[20], imm[30:21], 1'b0}
//   I_JALR  : {{20{imm[31]}}, imm[31:20]}
// ============================================================

`include "riscv_pkg.sv"
import riscv_pkg::*;

class extend_unit_scoreboard extends riscv_base_scoreboard #(extend_unit_seq_item);

    `uvm_component_utils(extend_unit_scoreboard)

    // ── Constructor ───────────────────────────────────────────
    function new(string name = "extend_unit_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ── golden_model ──────────────────────────────────────────
    // Mirrors the extend_unit RTL case statement exactly.
    virtual function bit [`DATA_WIDTH-1:0] golden_model(
            extend_unit_seq_item tx);

        bit [31:7] imm;
        imm = tx.imm;

        case (tx.imm_src)
            `I_TYPE:   return {{20{imm[31]}}, imm[31:20]};
            `S_TYPE:   return {{20{imm[31]}}, imm[31:25], imm[11:7]};
            `B_TYPE:   return {{20{imm[31]}}, imm[7], imm[30:25], imm[11:8], 1'b0};
            `U_LUI:    return {imm[31:12], 12'b0};
            `U_AUIPC:  return {imm[31:12], 12'b0};
            `J_TYPE:   return {{12{imm[31]}}, imm[19:12], imm[20], imm[30:21], 1'b0};
            `I_JALR:   return {{20{imm[31]}}, imm[31:20]};

            default: begin
                `uvm_warning("EXT_SBD",
                    $sformatf("Undefined imm_src=%3b — skipping check",
                              tx.imm_src))
                return {`DATA_WIDTH{1'bx}};
            end
        endcase
    endfunction

    // ── Helper: imm_src to string ─────────────────────────────
    function string imm_src_to_str(bit [2:0] src);
        case (src)
            `I_TYPE:   return "I_TYPE  (000)";
            `S_TYPE:   return "S_TYPE  (001)";
            `B_TYPE:   return "B_TYPE  (010)";
            `U_LUI:    return "U_LUI   (011)";
            `U_AUIPC:  return "U_AUIPC (100)";
            `J_TYPE:   return "J_TYPE  (101)";
            `I_JALR:   return "I_JALR  (110)";
            default:   return "UNDEF   (111)";
        endcase
    endfunction

    // ── check_result — overrides base to add display ──────────
    // Called for every transaction from the run_phase queue loop
    virtual function void check_result(extend_unit_seq_item tx);

        bit [`DATA_WIDTH-1:0] expected;
        expected = golden_model(tx);

        // Skip X result (undefined imm_src)
        if (^expected === 1'bx) begin
            `uvm_info("EXT_SBD",
                $sformatf(
                    "\n  [SKIP] imm_src=%-14s | imm=0x%06h | imm_ex=0x%08h | UNDEFINED — skipped",
                    imm_src_to_str(tx.imm_src), tx.imm, tx.imm_ex),
                UVM_HIGH)
            return;
        end

        // ── PASS ──────────────────────────────────────────────
        if (tx.imm_ex === expected) begin
            `uvm_info("EXT_SBD",
                $sformatf(
                    "\n  [PASS] imm_src=%-14s | imm[31:7]=0x%06h | imm[31]=%0b | actual=0x%08h | expected=0x%08h",
                    imm_src_to_str(tx.imm_src),
                    tx.imm,
                    tx.imm[31],
                    tx.imm_ex,
                    expected),
                UVM_HIGH)   // UVM_HIGH = only shown with +UVM_VERBOSITY=UVM_HIGH
            tx.pass = 1;

        // ── FAIL ──────────────────────────────────────────────
        end else begin
            `uvm_error("EXT_SBD",
                $sformatf(
                    "\n  ============================================\
                     \n  [FAIL] imm_src  = %-14s\
                     \n         imm[31:7]= 0x%06h\
                     \n         imm[31]  = %0b  (%s)\
                     \n         ACTUAL   = 0x%08h  (%032b)\
                     \n         EXPECTED = 0x%08h  (%032b)\
                     \n         MISMATCH = 0x%08h  (differing bits)\
                     \n  ============================================",
                    imm_src_to_str(tx.imm_src),
                    tx.imm,
                    tx.imm[31],
                    tx.imm[31] ? "NEGATIVE — upper bits should be 1s" :
                                 "POSITIVE — upper bits should be 0s",
                    tx.imm_ex,  tx.imm_ex,
                    expected,   expected,
                    tx.imm_ex ^ expected))
            tx.pass = 0;
        end

    endfunction

endclass : extend_unit_scoreboard

`endif // EXTEND_UNIT_SCOREBOARD_SV
