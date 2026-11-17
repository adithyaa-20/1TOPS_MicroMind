//=============================================================================
// InstructionFetchUnit_driver.sv
// Drives both the control inputs (pc_current, flush_i) and acts as the
// AXI4-Lite subordinate (drives arready / rdata / rresp / rvalid) per the
// timing/response knobs in each seq_item.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_DRIVER_SV
`define INSTRUCTIONFETCHUNIT_DRIVER_SV

class InstructionFetchUnit_driver extends uvm_driver #(InstructionFetchUnit_seq_item);

  `uvm_component_utils(InstructionFetchUnit_driver)

  virtual InstructionFetchUnit_if.DRIVER vif;
  static virtual InstructionFetchUnit_if.DRIVER s_vif;

  function new(string name = "InstructionFetchUnit_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual InstructionFetchUnit_if.DRIVER)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for driver")
    s_vif = vif;
  endfunction

  task run_phase(uvm_phase phase);
    // Idle defaults
    vif.drv_cb.pc_current         <= '0;
    vif.drv_cb.flush_i            <= 1'b0;
    vif.drv_cb.pc_freeze          <= 1'b0;
    vif.drv_cb.axi_arready        <= 1'b0;
    vif.drv_cb.axi_rvalid         <= 1'b0;
    vif.drv_cb.axi_rresp          <= 2'b00;
    vif.drv_cb.axi_rdata          <= '0;
    vif.drv_cb.illegal_state_req  <= 1'b0;

    wait (vif.rst_n === 1'b1);
    @(vif.drv_cb);

    forever begin
      InstructionFetchUnit_seq_item req;
      seq_item_port.get_next_item(req);

      if (req.force_illegal_state)
        do_force_illegal_state();

      if (req.inject_async_reset)
        do_async_reset_injection();

      if (req.ctrl_only)
        do_ctrl_only(req);
      else
        do_full_fetch(req);

      seq_item_port.item_done();
    end
  endtask

  //-----------------------------------------------------------
  // Control-only update: pc_current + optional single-cycle flush_i pulse.
  // Used for TC_DIR_11 (pc changes mid-transaction, no new AXI xfer) and
  // for background pc/flush toggling in TC_RAND_02.
  //-----------------------------------------------------------
  task automatic do_ctrl_only(InstructionFetchUnit_seq_item req);
    vif.drv_cb.pc_current <= req.pc_current;
    if (req.flush_assert) vif.drv_cb.flush_i <= 1'b1;
    @(vif.drv_cb);
    vif.drv_cb.flush_i <= 1'b0;
  endtask

  //-----------------------------------------------------------
  // Full AR + R handshake with configurable delay/response, and an
  // optional flush_i pulse fired `flush_offset` cycles after the item
  // starts (so it can land in ADDR or WAIT_R depending on the value chosen
  // by the sequence).
  //-----------------------------------------------------------
  task automatic do_full_fetch(InstructionFetchUnit_seq_item req);
    int unsigned cyc;
    bit flush_fired;
    bit rvalid_shadow;

    cyc = 0;
    flush_fired = 0;
    rvalid_shadow = 0;
    
    vif.drv_cb.pc_current <= req.pc_current;

    // -------- Address phase: hold arready low for ar_delay cycles --------
    vif.drv_cb.axi_arready <= 1'b0;
    if (!req.hold_arready_low) begin
      while (cyc < req.ar_delay) begin
        maybe_fire_flush(req, cyc, flush_fired);
        @(vif.drv_cb);
        cyc++;
      end
    vif.drv_cb.axi_arready <= 1'b1;
      begin
        bit [31:0] early_rdata;
        bit        rvalid_shadow;
        rvalid_shadow = 1'b0;
        early_rdata = $urandom();
        if (req.early_rvalid) begin
          // Drive rvalid one cycle early so it overlaps the ADDR->WAIT_R
          // transition, hitting rvalid=1,rready=0 for cond coverage (lines 95,134).
          vif.drv_cb.axi_rdata  <= early_rdata;
          vif.drv_cb.axi_rresp  <= req.rresp;
          vif.drv_cb.axi_rvalid <= 1'b1;
          rvalid_shadow = 1'b1;
        end
        begin
          int unsigned poll_cyc;
          poll_cyc = 0;
          do begin
            maybe_fire_flush(req, cyc, flush_fired);
            @(vif.drv_cb);
            cyc++;
            poll_cyc++;
            // Keep re-asserting rvalid every cycle the poll takes, not just
            // once. The original single pulse assumed the AR handshake
            // always lands on the first poll edge; it doesn't, and rvalid's
            // one-edge window was expiring before WAIT_R was even entered,
            // permanently stalling the FSM.
            if (req.early_rvalid) begin
              vif.drv_cb.axi_rdata  <= early_rdata;
              vif.drv_cb.axi_rresp  <= req.rresp;
              vif.drv_cb.axi_rvalid <= 1'b1;
              rvalid_shadow = 1'b1;
            end
            if (poll_cyc > req.watchdog_cycles)
              `uvm_fatal("AR_POLL_TIMEOUT",
                $sformatf("axi_arvalid never seen high after %0d cycles polling for pc=0x%08h stall_i=%0b rvalid_shadow=%0b rready=%0b fetch_valid=%0b fault=%0b",
                          poll_cyc, req.pc_current, vif.drv_cb.stall_i, rvalid_shadow,
                          vif.drv_cb.axi_rready, vif.drv_cb.fetch_valid, vif.drv_cb.instruction_access_fault))
          end while (!vif.drv_cb.axi_arvalid);
        end
      end
      vif.drv_cb.axi_arready <= 1'b0;
      if (req.early_rvalid) begin
        // The AR handshake edge above is the same edge state transitions
        // ADDR->WAIT_R; rready (==state==WAIT_R) is not yet high on that
        // edge (non-blocking update). rvalid must still be high on the
        // *next* edge, once rready has actually gone high, or rvalid&&rready
        // never coincide and the R handshake never completes - permanently
        // stalling the DUT in WAIT_R.
        maybe_fire_flush(req, cyc, flush_fired);
        @(vif.drv_cb);
        cyc++;
      end
    end
    else begin
      // TC_ILL_03: unresponsive bus - never ack, bounded by a watchdog so
      // the testbench itself cannot hang forever.
      while (cyc < req.watchdog_cycles) begin
        maybe_fire_flush(req, cyc, flush_fired);
        @(vif.drv_cb);
        cyc++;
      end
      return;
    end

    // -------- Data phase: hold rvalid low for r_delay cycles --------
     if (!req.early_rvalid) begin
      vif.drv_cb.axi_rvalid <= 1'b0;
      begin
        int unsigned r_cyc;
        r_cyc = 0;
        while (r_cyc < req.r_delay) begin
          maybe_fire_flush(req, cyc, flush_fired);
          @(vif.drv_cb);
          cyc++;
          r_cyc++;
        end
      end
      vif.drv_cb.axi_rdata  <= $urandom();
      vif.drv_cb.axi_rresp  <= req.rresp;
      vif.drv_cb.axi_rvalid <= 1'b1;
      maybe_fire_flush(req, cyc, flush_fired);
      @(vif.drv_cb);
    end
    vif.drv_cb.axi_rvalid <= 1'b0;
    `uvm_info("DBG_FETCH_END", $sformatf("pc=0x%08h early_rvalid=%0b ar_delay=%0d r_delay=%0d done at time=%0t", req.pc_current, req.early_rvalid, req.ar_delay, req.r_delay, $time), UVM_LOW)
  endtask

  task automatic maybe_fire_flush(InstructionFetchUnit_seq_item req, int unsigned cyc, ref bit fired);
    if (req.flush_assert && !fired && cyc == req.flush_offset) begin
      vif.drv_cb.flush_i <= 1'b1;
      fired = 1'b1;
    end
    else if (fired) begin
      vif.drv_cb.flush_i <= 1'b0;
    end
  endtask

  //-----------------------------------------------------------
  // TC_DIR_10 / TC_ILL_02: request tb_top's illegal-state watcher to force
  // dut.state = 2'b11 for one cycle.
  //-----------------------------------------------------------
  task automatic do_force_illegal_state();
    vif.drv_cb.illegal_state_req <= 1'b1;
    @(vif.drv_cb);
    vif.drv_cb.illegal_state_req <= 1'b0;
  endtask

  //-----------------------------------------------------------
  // TC_DIR_09: asynchronous reset mid-transaction. Deliberately bypasses the
  // clocking block since the point of the test is an *asynchronous* assertion.
  //-----------------------------------------------------------
  task automatic do_async_reset_injection();
    vif.pulse_async_reset(1);
    @(vif.drv_cb);
  endtask
  
  // Callable directly from a sequence body, bypassing the sequencer entirely.
  // Needed because start_item()/finish_item() on the normal item queue would
  // block until any outstanding fetch item completes (driver is single-
  // threaded/serial), which defeats the purpose of injecting an *async*,
  // mid-transaction reset -- see TC_DIR_16.
  static task inject_async_reset_now();
    s_vif.pulse_async_reset(1);
  endtask
endclass

`endif
