//=============================================================
// FetchStage_monitor.sv
//=============================================================
`ifndef FETCHSTAGE_MONITOR_SV
`define FETCHSTAGE_MONITOR_SV

class FetchStage_txn extends uvm_object;
  bit [2:0]  pc_src;
  bit        pc_freeze;
  bit [31:0] pc_target, jalr_pc, mret_pc, trap_pc;
  bit        if_id_stall, flush_i;
  bit        rst_n;

  bit [31:0] instr_out, pc_out, pc_current, pc_next_in;
  bit        buffer_empty;
  bit        buffer_full;

  bit [31:0] axi_araddr;
  bit        axi_arvalid, axi_arready;
  bit [31:0] axi_rdata;
  bit [1:0]  axi_rresp;
  bit        axi_rvalid, axi_rready;

  bit        stall_i;
  bit        instruction_access_fault;

  `uvm_object_utils_begin(FetchStage_txn)
    `uvm_field_int(pc_src,       UVM_ALL_ON)
    `uvm_field_int(pc_freeze,    UVM_ALL_ON)
    `uvm_field_int(pc_target,    UVM_ALL_ON)
    `uvm_field_int(jalr_pc,      UVM_ALL_ON)
    `uvm_field_int(mret_pc,      UVM_ALL_ON)
    `uvm_field_int(trap_pc,      UVM_ALL_ON)
    `uvm_field_int(if_id_stall,  UVM_ALL_ON)
    `uvm_field_int(flush_i,      UVM_ALL_ON)
    `uvm_field_int(rst_n,        UVM_ALL_ON)
    `uvm_field_int(instr_out,    UVM_ALL_ON)
    `uvm_field_int(pc_out,       UVM_ALL_ON)
    `uvm_field_int(pc_current,   UVM_ALL_ON)
    `uvm_field_int(pc_next_in,   UVM_ALL_ON)
    `uvm_field_int(buffer_empty, UVM_ALL_ON)
    `uvm_field_int(buffer_full, UVM_ALL_ON)
    `uvm_field_int(axi_araddr,   UVM_ALL_ON)
    `uvm_field_int(axi_arvalid,  UVM_ALL_ON)
    `uvm_field_int(axi_arready,  UVM_ALL_ON)
    `uvm_field_int(axi_rdata,    UVM_ALL_ON)
    `uvm_field_int(axi_rresp,    UVM_ALL_ON)
    `uvm_field_int(axi_rvalid,   UVM_ALL_ON)
    `uvm_field_int(axi_rready,   UVM_ALL_ON)
    `uvm_field_int(stall_i,      UVM_ALL_ON)
    `uvm_field_int(instruction_access_fault, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "FetchStage_txn");
    super.new(name);
  endfunction
endclass : FetchStage_txn

class FetchStage_monitor extends uvm_monitor;

  `uvm_component_utils(FetchStage_monitor)

  virtual FetchStage_if.MONITOR vif;
  uvm_analysis_port #(FetchStage_txn) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual FetchStage_if.MONITOR)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "FetchStage_monitor: virtual interface not set in config db")
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_txn txn;
    wait (vif.rst_n === 1'b1);
    forever begin
      @(vif.mon_cb);
      txn = FetchStage_txn::type_id::create("txn");

      txn.pc_src       = vif.mon_cb.pc_src;
      txn.pc_freeze     = vif.mon_cb.pc_freeze;
      txn.pc_target     = vif.mon_cb.pc_target;
      txn.jalr_pc       = vif.mon_cb.jalr_pc;
      txn.mret_pc       = vif.mon_cb.mret_pc;
      txn.trap_pc       = vif.mon_cb.trap_pc;
      txn.if_id_stall   = vif.mon_cb.if_id_stall;
      txn.flush_i       = vif.mon_cb.flush_i;
      txn.rst_n         = vif.rst_n;

      txn.instr_out     = vif.mon_cb.instr_out;
      txn.pc_out        = vif.mon_cb.pc_out;
      txn.pc_current    = vif.mon_cb.pc_current;
      txn.pc_next_in    = vif.mon_cb.pc_next_in;
      txn.buffer_empty  = vif.mon_cb.buffer_empty;
      txn.buffer_full   = vif.mon_cb.buffer_full;

      txn.axi_araddr    = vif.mon_cb.i_axi_araddr;
      txn.axi_arvalid   = vif.mon_cb.i_axi_arvalid;
      txn.axi_arready   = vif.mon_cb.i_axi_arready;
      txn.axi_rdata     = vif.mon_cb.i_axi_rdata;
      txn.axi_rresp     = vif.mon_cb.i_axi_rresp;
      txn.axi_rvalid    = vif.mon_cb.i_axi_rvalid;
      txn.axi_rready    = vif.mon_cb.i_axi_rready;

      txn.stall_i       = vif.mon_cb.stall_i;
      txn.instruction_access_fault = vif.mon_cb.instruction_access_fault;

      ap.write(txn);
    end
  endtask

endclass : FetchStage_monitor

`endif
