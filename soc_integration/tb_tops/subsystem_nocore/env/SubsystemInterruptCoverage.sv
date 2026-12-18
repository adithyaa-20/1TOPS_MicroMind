`ifndef SUBSYSTEMINTERRUPTCOVERAGE_INCLUDED_
`define SUBSYSTEMINTERRUPTCOVERAGE_INCLUDED_

// Interrupt coverage. Now a subscriber of IrqMonitor: every IrqTransaction (a change on the
// PLIC output or on any of the ten source lines) samples the covergroup. sample() is kept for
// callers that only have the source lines.
class SubsystemInterruptCoverage extends uvm_subscriber #(IrqTransaction);
  `uvm_component_utils(SubsystemInterruptCoverage)

  bit [9:0] intr_src_sample;
  bit       irq_sample;
  bit [3:0] irq_id_sample;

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
    cp_simultaneous: coverpoint $countones(intr_src_sample) {
      bins none   = {0};
      bins single = {1};
      bins multi  = {[2:$]};
    }
    // PLIC output: which source ID was presented to the core while irq was high
    cp_plic_id: coverpoint irq_id_sample iff (irq_sample) { bins src_id[] = {[1:9]}; }
  endgroup : interrupt_cg

  function new(string name = "SubsystemInterruptCoverage", uvm_component parent = null);
    super.new(name, parent);
    interrupt_cg = new();
  endfunction : new

  virtual function void write(IrqTransaction t);
    intr_src_sample = t.intr_src;
    irq_sample      = t.irq;
    irq_id_sample   = t.irq_id;
    interrupt_cg.sample();
  endfunction : write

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
