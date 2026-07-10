`ifndef HAZARD_IF_SV
`define HAZARD_IF_SV

// ============================================================
// FILE    : HazardUnit_if.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : SystemVerilog interface for the HazardUnit DUT.
//           Wraps all DUT inputs and outputs into a single
//           interface object. Clocking blocks ensure proper
//           setup/hold margins between TB and DUT.
//
// NOTE    : HazardUnit is purely combinational — no clock/reset
//           inside the DUT. The clock here is a TB convenience
//           clock so driver and monitor can synchronise on edges.
// ============================================================

`include "header.vh"

interface hazard_if (input logic clk);

    // ─────────────────────────────────────────────────────────
    // DUT INPUTS  (driven by driver)
    // ─────────────────────────────────────────────────────────
    logic [4:0]  inst_19_15;    // RS1 register address
    logic [4:0]  inst_24_20;    // RS2 register address
    logic [4:0]  rd_ie;         // Destination register in ID/IE stage
    logic        stall_i;       // Instruction fetch stall
    logic        stall_d;       // Data memory stall
    logic        reg_wr;        // Register write enable of ID/IE instruction
    logic        mem_r;         // Memory read enable of ID/IE instruction (load)
    logic        buffer_empty;  // Prefetch buffer empty
    logic        use_rs1;       // Decoded instruction reads RS1
    logic        use_rs2;       // Decoded instruction reads RS2
    logic        md_busy;       // Multiply/Divide unit busy
    logic        trap_flush;    // Trap/exception flush request
    logic [2:0]  pc_src;        // PC source select
    logic        branch_taken;

    // ─────────────────────────────────────────────────────────
    // DUT OUTPUTS  (sampled by monitor)
    // ─────────────────────────────────────────────────────────
    logic        pc_freeze;     // Freeze program counter
    logic        if_id_flush;   // Flush IF/ID pipeline register
    logic        if_id_stall;   // Stall IF/ID pipeline register
    logic        id_ie_flush;   // Flush ID/IE pipeline register
    logic        id_ie_stall;   // Stall ID/IE pipeline register
    logic        flush_buffer;  // Flush prefetch instruction buffer
    logic        fw_1;          // Forward data to RS1
    logic        fw_2;          // Forward data to RS2
    logic        flush_i;

    // ─────────────────────────────────────────────────────────
    // DRIVER CLOCKING BLOCK
    // Inputs driven 1ns BEFORE the rising edge (setup time)
    // ─────────────────────────────────────────────────────────
    clocking drv_cb @(posedge clk);
        default input  #1 output #1;
        output inst_19_15;
        output inst_24_20;
        output rd_ie;
        output stall_i;
        output stall_d;
        output reg_wr;
        output mem_r;
        output buffer_empty;
        output use_rs1;
        output use_rs2;
        output md_busy;
        output trap_flush;
        output pc_src;
	output branch_taken;
    endclocking

    // ─────────────────────────────────────────────────────────
    // MONITOR CLOCKING BLOCK
    // Outputs sampled 1ns AFTER the rising edge (hold time)
    // ─────────────────────────────────────────────────────────
    clocking mon_cb @(posedge clk);
        default input  #1 output #1;
        input  inst_19_15;
        input  inst_24_20;
        input  rd_ie;
        input  stall_i;
        input  stall_d;
        input  reg_wr;
        input  mem_r;
        input  buffer_empty;
        input  use_rs1;
        input  use_rs2;
        input  md_busy;
        input  trap_flush;
        input  pc_src;
	input  branch_taken;
        input  pc_freeze;
        input  if_id_flush;
        input  if_id_stall;
        input  id_ie_flush;
        input  id_ie_stall;
        input  flush_buffer;
        input  fw_1;
        input  fw_2;
	input  flush_i;
    endclocking

    // ─────────────────────────────────────────────────────────
    // MODPORT — restricts access per role
    // ─────────────────────────────────────────────────────────
    modport driver_mp  (clocking drv_cb, input clk);
    modport monitor_mp (clocking mon_cb, input clk);
    modport dut_mp (
        input  inst_19_15, inst_24_20, rd_ie,
               stall_i, stall_d, reg_wr, mem_r, buffer_empty,
               use_rs1, use_rs2, md_busy, trap_flush, pc_src,branch_taken,
        output pc_freeze, if_id_flush, if_id_stall,
               id_ie_flush, id_ie_stall, flush_buffer, fw_1, fw_2, flush_i 
    );

endinterface : hazard_if

`endif // HAZARD_IF_SV
