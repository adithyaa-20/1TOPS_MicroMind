`ifndef PC_IF_SV
`define PC_IF_SV

// ============================================================
// FILE    : pc_if.sv
// PURPOSE : SystemVerilog interface for PC block
//           Contains driver_cb and monitor_cb clocking blocks
// ============================================================

interface pc_if (input logic clk);

    // ── DUT SIGNALS ─────────────────────────────────────────
    logic        rst;
    logic        pc_freeze;
    logic        buffer_full;
    logic [31:0] mret_pc;
    logic [31:0] trap_pc;
    logic [31:0] pc_target;
    logic [31:0] jalr_pc;
    logic [2:0]  pc_src;
    logic [31:0] pc_current;   // output from DUT
    logic [31:0] pc_next;      // output from DUT

    // ── DRIVER CLOCKING BLOCK ───────────────────────────────
    // Drives inputs 1ns after posedge — avoids race with DUT
    clocking drv_cb @(posedge clk);
        default input #0 output #1;
        output rst;
        output pc_freeze;
        output buffer_full;
        output mret_pc;
        output trap_pc;
        output pc_target;
        output jalr_pc;
        output pc_src;
        input  pc_current;
        input  pc_next;
    endclocking

    // ── MONITOR CLOCKING BLOCK ──────────────────────────────
    // Samples all signals right at posedge
    clocking mon_cb @(posedge clk);
        default input #1step;
        input rst;
        input pc_freeze;
        input buffer_full;
        input mret_pc;
        input trap_pc;
        input pc_target;
        input jalr_pc;
        input pc_src;
        input pc_current;
        input pc_next;
    endclocking

endinterface

`endif
