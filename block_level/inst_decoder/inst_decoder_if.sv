`ifndef INST_DECODER_IF_SV
`define INST_DECODER_IF_SV
 
// ============================================================
// FILE    : inst_decoder_if.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Virtual interface for inst_decoder DUT
//           Purely combinational — no reset port.
//           stall_id=1 forces all outputs to 0 (RTL default).
// ============================================================
 
interface inst_decoder_if (input logic clk);
 
    // ── DUT input ports ───────────────────────────────────────
    logic [31:0] inst_out;      // 32-bit instruction word
    logic        stall_id;      // pipeline stall — HIGH = all outputs 0
 
    // ── DUT output ports ──────────────────────────────────────
    logic [6:0]  op_code;
    logic [2:0]  fn_3;
    logic [6:0]  fn_7;
    logic [4:0]  rs_1;
    logic [4:0]  rs_2;
    logic [4:0]  rd;
    logic [31:0] imm;
    logic        illegal_inst;
    logic        ecall;
    logic        ebreak;
    logic        csr_enable;
    logic        mret;
 
    // ── Driver clocking block ─────────────────────────────────
    clocking drv_cb @(posedge clk);
        default input #1 output #1;
        output inst_out;
        output stall_id;
    endclocking
 
    // ── Monitor clocking block ────────────────────────────────
    clocking mon_cb @(posedge clk);
        default input #1;
        input inst_out;
        input stall_id;
        input op_code;
        input fn_3;
        input fn_7;
        input rs_1;
        input rs_2;
        input rd;
        input imm;
        input illegal_inst;
        input ecall;
        input ebreak;
        input csr_enable;
        input mret;
    endclocking
 
    // ── Modports ─────────────────────────────────────────────
    modport drv_mp (clocking drv_cb, input clk);
    modport mon_mp (clocking mon_cb, input clk);
 
endinterface : inst_decoder_if
 
`endif // INST_DECODER_IF_SV
