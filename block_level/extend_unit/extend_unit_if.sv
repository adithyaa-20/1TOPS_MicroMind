`ifndef EXTEND_UNIT_IF_SV
`define EXTEND_UNIT_IF_SV


 
// ============================================================
// FILE    : extend_unit_if.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Virtual interface for the extend_unit DUT
//           Port widths mirror the DUT exactly:
//             imm[31:7]  — 25-bit immediate slice from instr
//             imm_src[2:0] — immediate type selector
//             imm_ex[31:0] — sign/zero extended output
// ============================================================
 
interface extend_unit_if (input logic clk);
 
    // ── DUT ports ────────────────────────────────────────────
    logic [31:7] imm;       // instr[31:7] — 25 bits
    logic [2:0]  imm_src;   // immediate type selector
    logic [31:0] imm_ex;    // extended immediate output
 
    // ── Driver clocking block — inputs to DUT ─────────────────
    clocking drv_cb @(posedge clk);
        default input  #1 output #1;
        output imm;
        output imm_src;
    endclocking
 
    // ── Monitor clocking block — sample all ports ─────────────
    clocking mon_cb @(posedge clk);
        default input #1;
        input imm;
        input imm_src;
        input imm_ex;
    endclocking
 
    // ── Modports ─────────────────────────────────────────────
    modport drv_mp (clocking drv_cb, input clk);
    modport mon_mp (clocking mon_cb, input clk);
 
endinterface : extend_unit_if
 
`endif // EXTEND_UNIT_IF_SV
