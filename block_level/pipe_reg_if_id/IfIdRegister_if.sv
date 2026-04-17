`ifndef IFIDREGISTER_IF_SV
`define IFIDREGISTER_IF_SV

// ============================================================
// FILE    : IfIdRegister_if.sv
// DUT     : IfIdRegister
// PURPOSE : SystemVerilog interface — all DUT ports.
//           drv_cb  : driver  clocking block (synchronous inputs)
//           mon_cb  : monitor clocking block (all inputs + outputs)
//           rst_n is driven DIRECTLY (async, outside clocking block)
//           if_id_stall is driven directly (can change async)
// Port list from RTL:
//   Inputs : instr_out_in[31:0], pc_out_in[31:0], pc_next_in[31:0],
//            buffer_empty_in, rst_n, clk,
//            if_id_flush_mux, if_id_stall
//   Outputs: instr_out[31:0],  pc_out[31:0],  pc_next[31:0],
//            buffer_empty,
//            instr_19_15[4:0] (comb), instr_24_20[4:0] (comb)
// ============================================================

interface IfIdRegister_if (input logic clk);

    // ── Inputs ────────────────────────────────────────────────
    logic [31:0] instr_out_in;
    logic [31:0] pc_out_in;
    logic [31:0] pc_next_in;
    logic        buffer_empty_in;
    logic        rst_n;           // async active-low — driven directly
    logic        if_id_flush_mux;
    logic        if_id_stall;

    // ── Registered outputs ────────────────────────────────────
    logic [31:0] instr_out;
    logic [31:0] pc_out;
    logic [31:0] pc_next;
    logic        buffer_empty;

    // ── Combinational outputs (field extractions) ─────────────
    logic [4:0]  instr_19_15;
    logic [4:0]  instr_24_20;

    // ── Driver clocking block ─────────────────────────────────
    // Drives 1 ns after posedge; sampled by DUT on posedge clk.
    // rst_n / if_id_stall NOT in CB — driven directly for
    // asynchronous / immediate effect.
    clocking drv_cb @(posedge clk);
        default input #1 output #1;
        output instr_out_in;
        output pc_out_in;
        output pc_next_in;
        output buffer_empty_in;
        output if_id_flush_mux;
        output if_id_stall;
    endclocking

    // ── Monitor clocking block ────────────────────────────────
    // Samples 1 ns after posedge (registered outputs settled).
    clocking mon_cb @(posedge clk);
        default input #1;
        input instr_out_in;
        input pc_out_in;
        input pc_next_in;
        input buffer_empty_in;
        input if_id_flush_mux;
        input if_id_stall;
        input instr_out;
        input pc_out;
        input pc_next;
        input buffer_empty;
        input instr_19_15;
        input instr_24_20;
    endclocking

    // ── Modports ──────────────────────────────────────────────
    modport DRV_MP (clocking drv_cb,
                    output rst_n, if_id_stall,
                    input  clk);
    modport MON_MP (clocking mon_cb,
                    input  rst_n, if_id_stall, clk);

endinterface : IfIdRegister_if

`endif // IFIDREGISTER_IF_SV
