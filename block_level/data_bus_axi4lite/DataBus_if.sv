`ifndef DATABUS_IF_SV
`define DATABUS_IF_SV

`include "uvm_macros.svh"
import uvm_pkg::*;

interface DataBus_if;
  logic clk;
  logic rst_n;

  // Request/datapath side (Agent 2)
  logic        mem_r;
  logic        mem_wr;
  logic [2:0]  funct3;
  logic [31:0] alu_result;
  logic [31:0] rd2;

  // Status outputs from DUT (real ports)
  logic [31:0] load_data;
  logic        stall_d;
  logic        load_fault;
  logic        store_fault;
  logic        misalign_load;
  logic        misalign_store;

  // AXI4-Lite master port — axi_ prefixed (matches DUT exactly)
  logic [31:0] axi_araddr;
  logic        axi_arvalid;
  logic        axi_arready;

  logic [31:0] axi_rdata;
  logic [1:0]  axi_rresp;
  logic        axi_rvalid;
  logic        axi_rready;

  logic [31:0] axi_awaddr;
  logic        axi_awvalid;
  logic        axi_awready;

  logic [31:0] axi_wdata;
  logic [3:0]  axi_wstrb;
  logic        axi_wvalid;
  logic        axi_wready;

  logic [1:0]  axi_bresp;
  logic        axi_bvalid;
  logic        axi_bready;

  //---------------------------------------------------------------------
  // A01: arvalid must remain stable until arready sampled
  //---------------------------------------------------------------------
  property p_a01_arvalid_stable;
    @(posedge clk) disable iff (!rst_n)
    axi_arvalid && !axi_arready |=> axi_arvalid;
  endproperty
  a01_arvalid_stable_chk: assert property (p_a01_arvalid_stable)
    else `uvm_error("IF_SVA", "A01: arvalid deasserted before arready handshake")

  //---------------------------------------------------------------------
  // A02: awvalid/wvalid must remain stable until their respective ready
  //---------------------------------------------------------------------
  property p_a02_awvalid_stable;
    @(posedge clk) disable iff (!rst_n)
    axi_awvalid && !axi_awready |=> axi_awvalid;
  endproperty
  a02_awvalid_stable_chk: assert property (p_a02_awvalid_stable)
    else `uvm_error("IF_SVA", "A02: awvalid deasserted before awready handshake")

  property p_a02_wvalid_stable;
    @(posedge clk) disable iff (!rst_n)
    axi_wvalid && !axi_wready |=> axi_wvalid;
  endproperty
  a02b_wvalid_stable_chk: assert property (p_a02_wvalid_stable)
    else `uvm_error("IF_SVA", "A02b: wvalid deasserted before wready handshake")

  //---------------------------------------------------------------------
  // Modports
  //---------------------------------------------------------------------

  modport req_mp (
    input  clk, rst_n, stall_d,
    output mem_r, mem_wr, funct3, alu_result, rd2
  );

  modport axi_mp (
    input  clk, rst_n,
    input  axi_araddr, axi_arvalid, axi_rready,
    input  axi_awaddr, axi_awvalid,
    input  axi_wdata, axi_wstrb, axi_wvalid,
    input  axi_bready,
    output axi_arready, axi_rdata, axi_rresp, axi_rvalid,
    output axi_awready, axi_wready, axi_bresp, axi_bvalid
  );

  modport req_mon_mp (
    input clk, rst_n, stall_d,
    input mem_r, mem_wr, funct3, alu_result, rd2,
    input load_data, load_fault, store_fault, misalign_load, misalign_store
  );

  modport mon_mp (
    input clk, rst_n, stall_d,
    input mem_r, mem_wr, funct3, alu_result, rd2,
    input load_data, load_fault, store_fault, misalign_load, misalign_store,
    input axi_araddr, axi_arvalid, axi_arready,
    input axi_rdata, axi_rresp, axi_rvalid, axi_rready,
    input axi_awaddr, axi_awvalid, axi_awready,
    input axi_wdata, axi_wstrb, axi_wvalid, axi_wready,
    input axi_bresp, axi_bvalid, axi_bready
  );
  // Internal DUT state, force control (probed/forced hierarchically in tb_top)
  logic [2:0] dut_state;
  logic       force_state_en;
  logic [2:0] force_state_val;

  clocking drv_cb @(posedge clk);
    output mem_r, mem_wr, funct3, alu_result, rd2;
    output axi_arready, axi_rdata, axi_rresp, axi_rvalid;
    output axi_awready, axi_wready;
    output axi_bresp, axi_bvalid;
    input  stall_d, load_fault, store_fault, misalign_load, misalign_store;
    input  axi_arvalid, axi_awvalid, axi_wvalid, axi_wdata, axi_wstrb, axi_bready, axi_rready;
    input  dut_state;
  endclocking

  clocking mon_cb @(posedge clk);
    input dut_state;
    input mem_r, mem_wr, funct3, alu_result, rd2;
    input load_data, load_fault, store_fault, misalign_load, misalign_store;
    input axi_araddr, axi_arvalid, axi_arready;
    input axi_rdata, axi_rresp, axi_rvalid, axi_rready;
    input axi_awaddr, axi_awvalid, axi_awready;
    input axi_wdata, axi_wstrb, axi_wvalid, axi_wready;
    input axi_bresp, axi_bvalid, axi_bready;
  endclocking

endinterface : DataBus_if

`endif // DATABUS_IF_SV
