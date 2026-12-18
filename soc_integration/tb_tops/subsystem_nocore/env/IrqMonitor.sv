`ifndef IRQMONITOR_INCLUDED_
`define IRQMONITOR_INCLUDED_

// Passive IRQ VIP monitor: watches the PLIC output towards the core (irq, irq_id) and the ten
// source lines into the PLIC, and publishes one IrqTransaction per cycle in which anything changed.
// It drives nothing. Checks:
//   * no X/Z on the interrupt lines once they have been seen known after reset
//   * irq asserted together with irq_id = 0 is an error
//   * irq_id outside 1..max_id is a warning
class IrqMonitor extends uvm_monitor;
  `uvm_component_utils(IrqMonitor)

  virtual irq_if vif;
  uvm_analysis_port #(IrqTransaction) irqAp;

  int unsigned max_id = 9;                 // wired sources are 1..9 (intr_src[0] is tied low)
  int unsigned n_irq_rise, n_irq_fall, n_id_change, n_src_change, n_err;

  function new(string name = "IrqMonitor", uvm_component parent = null);
    super.new(name, parent);
    irqAp = new("irqAp", this);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual irq_if)::get(this, "", "irq_vif", vif))
      `uvm_fatal("IRQ_MON", "Couldn't get irq_vif from config_db")
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
    bit        armed;
    bit        p_irq;
    bit [3:0]  p_id;
    bit [9:0]  p_src;
    bit        c_irq;
    bit [3:0]  c_id;
    bit [9:0]  c_src;
    bit        rise, fall, idchg, srcchg;
    IrqTransaction tx;

    armed = 0;
    forever begin
      @(posedge vif.clk);
      if ($isunknown({vif.irq, vif.irq_id, vif.intr_src})) begin
        if (armed) begin
          n_err++;
          `uvm_error("IRQ_MON", $sformatf("unknown value on interrupt lines: irq=%b id=%b intr_src=%b", vif.irq, vif.irq_id, vif.intr_src))
        end
        continue;
      end
      c_irq = vif.irq;  c_id = vif.irq_id;  c_src = vif.intr_src;
      if (!armed) begin                    // first known sample after reset: take it as the baseline
        armed = 1;  p_irq = c_irq;  p_id = c_id;  p_src = c_src;
        continue;
      end
      rise   = (c_irq && !p_irq);
      fall   = (!c_irq && p_irq);
      idchg  = (c_irq && p_irq && (c_id != p_id));
      srcchg = (c_src != p_src);

      if (c_irq && c_id == 0) begin
        n_err++;
        `uvm_error("IRQ_MON", "irq asserted with irq_id = 0")
      end else if (c_irq && c_id > max_id) begin
        `uvm_warning("IRQ_MON", $sformatf("irq_id %0d is outside 1..%0d", c_id, max_id))
      end

      if (rise || fall || idchg || srcchg) begin
        tx = IrqTransaction::type_id::create("tx");
        tx.kind     = rise ? IrqTransaction::IRQ_RISE : fall ? IrqTransaction::IRQ_FALL :
                      idchg ? IrqTransaction::IRQ_ID_CHANGE : IrqTransaction::SRC_CHANGE;
        tx.irq      = c_irq;
        tx.irq_id   = c_id;
        tx.intr_src = c_src;
        tx.t        = $time;
        if (rise)   n_irq_rise++;
        if (fall)   n_irq_fall++;
        if (idchg)  n_id_change++;
        if (srcchg) n_src_change++;
        `uvm_info("IRQ_MON", tx.convert2string(), UVM_HIGH)
        irqAp.write(tx);
      end
      p_irq = c_irq;  p_id = c_id;  p_src = c_src;
    end
  endtask : run_phase

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("IRQ_MON", $sformatf("summary: irq rise %0d, irq fall %0d, id change %0d, source change %0d, check errors %0d",
              n_irq_rise, n_irq_fall, n_id_change, n_src_change, n_err), UVM_LOW)
  endfunction : report_phase

endclass : IrqMonitor

`endif
