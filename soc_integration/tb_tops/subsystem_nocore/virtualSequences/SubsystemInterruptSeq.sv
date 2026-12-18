`ifndef SUBSYSTEMINTERRUPTSEQ_INCLUDED_
`define SUBSYSTEMINTERRUPTSEQ_INCLUDED_

// =============================================================================
// SubsystemInterruptSeq  -  P1, test plan section 6.6 "Interrupt Integration"
//
// Covers   6.6.1  connectivity (UART source: real peripheral -> PLIC; others only if +IRQ_FORCE_<id> given)
//          6.6.2  individual interrupt source        6.6.3  source identification (irq id == source id)
//          6.6.4  propagation to the PLIC            6.6.5  pending state
//          6.6.6  enable                             6.6.7  masking
//          6.6.8  priority / threshold               6.6.9  claim
//          6.6.10 completion (source can interrupt again)   6.6.11 deassertion
//          6.6.16 interrupt state after reset (run as the FIRST test after reset)
//          6.2.10 reset value of PLIC IE0 / THRESHOLD
//
// One source at a time. Sources that cannot be triggered are reported as SKIPPED, never as PASS.
// Observed: PLIC registers over AXI-Lite (IP, CC0) and soc_top plic_irq_o / plic_irq_id_o.
// Multiple / simultaneous sources: SubsystemMultiInterruptSeq.
// =============================================================================
class SubsystemInterruptSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemInterruptSeq)

  function new(string name = "SubsystemInterruptSeq");
    super.new(name);
  endfunction : new

  // ---- 6.6.16 / 6.2.10 : state right after reset (nothing written yet) ----
  task baseline_after_reset();
    bit [31:0] ip, c, ie, thr;
    bit        irq;
    bit [3:0]  id;
    bit        rd_ok;
    plic_rd(PLIC_IP, ip);      result("6.6.16", ip === 32'h0, $sformatf("PLIC pending after reset = 0x%08h (expect 0)", ip));
    plic_rd(PLIC_CC, c);       result("6.6.16", c  === 32'h0, $sformatf("PLIC claim with nothing pending = 0x%08h (expect 0)", c));
    rd_ok = read_irq(irq, id);
    if (rd_ok) result("6.6.16", irq === 1'b0, $sformatf("plic_irq_o after reset = %0b (expect 0)", irq));
    else       skip("6.6.16", "plic_irq_o not readable: check +IRQ_PATH / -debug_access");
    plic_rd(PLIC_IE0, ie);     result("6.2.10", ie  === 32'h0, $sformatf("PLIC IE0 reset value 0x%08h (expect 0)", ie));
    plic_rd(PLIC_THR, thr);    result("6.2.10", thr === 32'h0, $sformatf("PLIC THRESHOLD reset value 0x%08h (expect 0)", thr));
  endtask : baseline_after_reset

  // ---- 6.6.6 / 6.6.8 register side (no event needed) ----
  task enable_and_priority_registers();
    bit [31:0] d;
    for (int unsigned s = 1; s <= N_SOURCE; s++) begin
      plic_ie(32'h1 << s);  plic_rd(PLIC_IE0, d);
      result("6.6.6", d[s] === 1'b1 && (d & ~(32'h1 << s)) === 32'h0, $sformatf("IE0 bit %0d writable, other bits unaffected (0x%08h)", s, d));
      plic_prio(s, 32'h1);  plic_rd(PLIC_PRIO0 + 4*s, d);
      result("6.6.8", d[0] === 1'b1, $sformatf("PRIO%0d accepts a value (read 0x%08h)", s, d));
      plic_prio(s, 32'h0);
    end
    plic_ie(32'h0);
  endtask : enable_and_priority_registers

  // ---- one source, full event path ----
  task run_source(int unsigned s);
    bit        ok, seen, low;
    bit [3:0]  id;
    bit [31:0] ip, c;
    string     nm;
    nm = irq_src[s].name;

    plic_quiesce();
    trigger_irq(s, ok);
    if (!ok) begin skip("6.6.2", $sformatf("source %0d (%s) has no trigger", s, nm)); return; end
    settle();

    // 6.6.2 / 6.6.4 / 6.6.5 : event reaches the PLIC, pending bit set
    plic_rd(PLIC_IP, ip);
    result("6.6.2/4/5", ip[s] === 1'b1, $sformatf("source %0d (%s): pending bit set, IP=0x%08h", s, nm, ip));
    // 6.6.3 : only this source identified
    result("6.6.3", ip === (32'h1 << s), $sformatf("source %0d (%s): only its own pending bit is set (IP=0x%08h)", s, nm, ip));

    // 6.6.7 : masked (IE=0) -> no interrupt, claim returns 0
    plic_prio(s, 32'h1);  plic_ie(32'h0);  plic_thr(32'h0);
    hold_low(200, low);
    result("6.6.7", low, $sformatf("source %0d masked (IE=0): plic_irq_o stays low", s));
    plic_rd(PLIC_CC, c);
    result("6.6.7", c === 32'h0, $sformatf("source %0d masked: claim returns 0 (got %0d)", s, c));
    plic_rd(PLIC_IP, ip);
    if (ip[s] !== 1'b1) begin   // a claim of nothing must not clear the pending bit
      result("6.6.7", 1'b0, $sformatf("source %0d: pending bit lost by a claim that returned 0", s));
    end

    // 6.6.6 / 6.6.8 : enabled but priority 0 -> no interrupt
    plic_prio(s, 32'h0);  plic_ie(32'h1 << s);
    hold_low(200, low);
    result("6.6.8", low, $sformatf("source %0d enabled with priority 0: plic_irq_o stays low", s));

    // 6.6.6 / 6.6.3 : enabled, priority 1 > threshold 0 -> interrupt with the right id
    plic_prio(s, 32'h1);
    wait_irq(1'b1, 1000, seen, id);
    result("6.6.6", seen, $sformatf("source %0d enabled, priority 1 > threshold 0: plic_irq_o asserted", s));
    result("6.6.3", seen && (id == s), $sformatf("plic_irq_id_o = %0d (expect %0d)", id, s));

    // 6.6.8 : priority == threshold -> masked
    plic_thr(32'h1);
    settle();
    wait_irq(1'b0, 400, seen, id);
    result("6.6.8", seen, $sformatf("source %0d priority == threshold: plic_irq_o low", s));
    plic_thr(32'h0);
    wait_irq(1'b1, 1000, seen, id);
    result("6.6.8", seen, $sformatf("source %0d priority > threshold again: plic_irq_o high", s));

    // 6.6.9 : claim returns the source id, pending clears, output drops
    plic_rd(PLIC_CC, c);
    result("6.6.9", c === s, $sformatf("claim returns source id %0d (got %0d)", s, c));
    settle();
    plic_rd(PLIC_IP, ip);
    result("6.6.9", ip[s] === 1'b0, $sformatf("pending bit %0d cleared by claim (IP=0x%08h)", s, ip));
    wait_irq(1'b0, 400, seen, id);
    result("6.6.9", seen, $sformatf("plic_irq_o drops after claim of source %0d", s));

    // 6.6.11 : clear the peripheral condition, then complete
    clear_irq(s);
    settle();
    plic_wr(PLIC_CC, s);                                              // 6.6.10 : completion
    settle();
    plic_rd(PLIC_IP, ip);
    result("6.6.11", ip === 32'h0, $sformatf("source %0d condition cleared and completed: nothing pending (IP=0x%08h)", s, ip));
    wait_irq(1'b0, 400, seen, id);
    result("6.6.11", seen, $sformatf("source %0d: plic_irq_o low after deassertion", s));

    // 6.6.10 : the source can interrupt again after completion
    trigger_irq(s, ok);
    settle();
    plic_rd(PLIC_IP, ip);
    result("6.6.10", ip[s] === 1'b1, $sformatf("source %0d re-arms after completion (IP=0x%08h)", s, ip));
    plic_rd(PLIC_CC, c);
    clear_irq(s);  settle();
    plic_wr(PLIC_CC, s);
    plic_quiesce();
  endtask : run_source

  task body();
    bit any;
    init_common();
    check_capture();
    if (!cap_ok) begin
      result("6.6.x", 1'b0, "read-data capture not verified: no interrupt result can be trusted");
      summary();
      return;
    end

    baseline_after_reset();                 // keep this FIRST: it needs a freshly reset DUT
    enable_and_priority_registers();

    for (int unsigned s = 1; s <= N_SOURCE; s++) begin
      if (can_trigger(s)) begin any = 1; run_source(s); end
      else skip("6.6.2", $sformatf("source %0d has no trigger (use +UART_IRQ_ID=<id> for the UART, or +IRQ_FORCE_%0d=<net>)", s, s));
    end
    if (!any) result("6.6.1", 1'b0, "no interrupt source could be triggered: connectivity NOT demonstrated");

    plic_quiesce();
    summary();
  endtask : body

endclass : SubsystemInterruptSeq

`endif

