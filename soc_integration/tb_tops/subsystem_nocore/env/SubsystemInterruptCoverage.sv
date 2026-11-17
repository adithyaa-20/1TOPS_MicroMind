`ifndef SUBSYSTEMINTERRUPTCOVERAGE_INCLUDED_
`define SUBSYSTEMINTERRUPTCOVERAGE_INCLUDED_

// ── Samples intr_src[9:0] directly off the DUT boundary via a virtual
//    interface handle set in build_phase — NOT an analysis-port subscriber,
//    since interrupt sources are plain signals, not AVIP transactions.
class SubsystemInterruptCoverage extends uvm_component;
  `uvm_component_utils(SubsystemInterruptCoverage)

  bit [9:0] intr_src_sample;

  covergroup interrupt_cg;
    option.per_instance = 1;
    cp_uart:    coverpoint intr_src_sample[1] { bins fired = {1}; }
    cp_gpio:    coverpoint intr_src_sample[2] { bins fired = {1}; }
    cp_spi0:    coverpoint intr_src_sample[3] { bins fired = {1}; }
    cp_spi1:    coverpoint intr_src_sample[4] { bins fired = {1}; }
    cp_i2c:     coverpoint intr_src_sample[5] { bins fired = {1}; }
    cp_timer0c: coverpoint intr_src_sample[6] { bins fired = {1}; } // timer0 compare
    cp_timer0o: coverpoint intr_src_sample[7] { bins fired = {1}; } // timer0 overflow
    cp_timer1c: coverpoint intr_src_sample[8] { bins fired = {1}; } // timer1 compare
    cp_timer1o: coverpoint intr_src_sample[9] { bins fired = {1}; } // timer1 overflow
    // Stretch goal per runbook: simultaneous multi-source combinations
    cp_simultaneous: coverpoint $countones(intr_src_sample) {
      bins none   = {0};
      bins single = {1};
      bins multi  = {[2:$]};
    }
  endgroup : interrupt_cg

  function new(string name = "SubsystemInterruptCoverage", uvm_component parent = null);
    super.new(name, parent);
    interrupt_cg = new();
  endfunction : new

  // ── Called once per clock (or per observed change) by the enclosing
  //    virtual sequence / monitor driving Step 11's interrupt reference
  //    model — wire this in once that model exists.
  function void sample(bit [9:0] intr_src_i);
    intr_src_sample = intr_src_i;
    interrupt_cg.sample();
  endfunction : sample

  function void report_phase(uvm_phase phase);
    `uvm_info("IRQ_COVERAGE_REPORT",
      $sformatf("interrupt_cg=%0.2f%%", interrupt_cg.get_coverage()),
      UVM_LOW)
  endfunction : report_phase

endclass : SubsystemInterruptCoverage

`endif
