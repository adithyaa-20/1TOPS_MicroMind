//=============================================================================
// InstructionFetchUnit_monitor.sv
// Passive: samples the full interface every clock edge and broadcasts a
// per-cycle snapshot to the scoreboard and coverage collector.
//
// FIX (this revision): now also samples illegal_state_req so the scoreboard
// can observe tb_top's async illegal-state force and keep its shadow FSM
// synchronized with the DUT during TC_DIR_10 / TC_ILL_02.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_MONITOR_SV
`define INSTRUCTIONFETCHUNIT_MONITOR_SV

class InstructionFetchUnit_mon_txn extends uvm_sequence_item;

  bit                rst_n;
  bit [31:0]         pc_current;
  bit                flush_i;

  bit [31:0]         axi_araddr;
  bit                axi_arvalid;
  bit                axi_arready;

  bit [31:0]         axi_rdata;
  bit [1:0]          axi_rresp;
  bit                axi_rvalid;
  bit                axi_rready;

  bit [31:0]         instr_fetch_out;
  bit [31:0]         pc_current_o;
  bit                fetch_valid;
  bit                stall_i;
  bit                instruction_access_fault;
  bit                illegal_state_req;
  bit [1:0]          dut_state;

  `uvm_object_utils(InstructionFetchUnit_mon_txn)

  function new(string name = "InstructionFetchUnit_mon_txn");
    super.new(name);
  endfunction

endclass

class InstructionFetchUnit_monitor extends uvm_monitor;

  `uvm_component_utils(InstructionFetchUnit_monitor)

  virtual InstructionFetchUnit_if.MONITOR vif;

  uvm_analysis_port #(InstructionFetchUnit_mon_txn) ap;

  function new(string name = "InstructionFetchUnit_monitor", uvm_component parent = null);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual InstructionFetchUnit_if.MONITOR)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for monitor")
  endfunction

  task run_phase(uvm_phase phase);
      fork
        forever begin
          @(vif.mon_cb);
          sample_and_publish();
        end
        forever begin
          @(negedge vif.rst_n);
          publish_async_reset();
        end
      join
  endtask

  task automatic publish_async_reset();
        InstructionFetchUnit_mon_txn t = InstructionFetchUnit_mon_txn::type_id::create("t");
        t.rst_n = 1'b0;
        ap.write(t);
  endtask

  function void sample_and_publish();
    InstructionFetchUnit_mon_txn t = InstructionFetchUnit_mon_txn::type_id::create("t");
    t.rst_n                     = vif.rst_n;
    t.pc_current                = vif.mon_cb.pc_current;
    t.flush_i                   = vif.mon_cb.flush_i;
    t.axi_araddr                = vif.mon_cb.axi_araddr;
    t.axi_arvalid                = vif.mon_cb.axi_arvalid;
    t.axi_arready                = vif.mon_cb.axi_arready;
    t.axi_rdata                  = vif.mon_cb.axi_rdata;
    t.axi_rresp                  = vif.mon_cb.axi_rresp;
    t.axi_rvalid                 = vif.mon_cb.axi_rvalid;
    t.axi_rready                 = vif.mon_cb.axi_rready;
    t.instr_fetch_out            = vif.mon_cb.instr_fetch_out;
    t.pc_current_o               = vif.mon_cb.pc_current_o;
    t.fetch_valid                = vif.mon_cb.fetch_valid;
    t.stall_i                    = vif.mon_cb.stall_i;
    t.instruction_access_fault   = vif.mon_cb.instruction_access_fault;
    t.illegal_state_req          = vif.mon_cb.illegal_state_req;
    t.dut_state                  = vif.mon_cb.dut_state;
    ap.write(t);
  endfunction

endclass

`endif
