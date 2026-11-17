`ifndef HAZARD_IF_SV
`define HAZARD_IF_SV

// ============================================================
// FILE    : HazardUnit_if.sv
// BLOCK   : Hazard Unit
// PURPOSE : Interface for the HazardUnit DUT (combinational DUT,
//           TB clock only for driver/monitor synchronisation).
// ============================================================

`include "header.vh"

interface hazard_if (input logic clk);

    // ---------------- DUT INPUTS ----------------
    logic [4:0]  inst_19_15;
    logic [4:0]  inst_24_20;
    logic [4:0]  rd_ie;
    logic        stall_i;
    logic        stall_d;
    logic        reg_wr;
    logic        mem_r;
    logic        buffer_empty;
    logic        use_rs1;
    logic        use_rs2;
    logic        md_busy;
    logic        md_req;
    logic        trap_flush;
    logic [2:0]  pc_src;
    logic        branch_taken;
    logic        csr_enable;
    logic        csr_imm_sel;
    logic [11:0] csr_addr_id;     // NEW
    logic [11:0] csr_addr_ie;     // NEW
    logic        csr_enable_ie;   // NEW

    // ---------------- DUT OUTPUTS ----------------
    logic        pc_freeze;
    logic        if_id_flush;
    logic        if_id_stall;
    logic        id_ie_flush;
    logic        id_ie_stall;
    logic        flush_buffer;
    logic        fw_1;
    logic        fw_2;
    logic        flush_i;

    // ---------------- DRIVER CLOCKING BLOCK ----------------
    clocking drv_cb @(posedge clk);
        default input #1 output #1;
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
        output md_req;
        output trap_flush;
        output pc_src;
        output branch_taken;
        output csr_enable;
        output csr_imm_sel;
        output csr_addr_id;       // NEW
        output csr_addr_ie;       // NEW
        output csr_enable_ie;     // NEW
    endclocking

    // ---------------- MONITOR CLOCKING BLOCK ----------------
    clocking mon_cb @(negedge clk);
        default input #1 output #1;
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
        input  md_req;
        input  trap_flush;
        input  pc_src;
        input  branch_taken;
        input  csr_enable;
        input  csr_imm_sel;
        input  csr_addr_id;       // NEW
        input  csr_addr_ie;       // NEW
        input  csr_enable_ie;     // NEW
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

    modport driver_mp  (clocking drv_cb, input clk);
    modport monitor_mp (clocking mon_cb, input clk);
    modport dut_mp (
        input  inst_19_15, inst_24_20, rd_ie,
               stall_i, stall_d, reg_wr, mem_r, buffer_empty,
               use_rs1, use_rs2, md_busy, md_req, trap_flush, pc_src, branch_taken,
               csr_enable, csr_imm_sel, csr_addr_id, csr_addr_ie, csr_enable_ie,
        output pc_freeze, if_id_flush, if_id_stall,
               id_ie_flush, id_ie_stall, flush_buffer, fw_1, fw_2, flush_i
    );

endinterface : hazard_if

`endif // HAZARD_IF_SV
