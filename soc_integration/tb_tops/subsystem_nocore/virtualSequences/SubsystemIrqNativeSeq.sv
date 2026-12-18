`ifndef SUBSYSTEMIRQNATIVESEQ_INCLUDED_
`define SUBSYSTEMIRQNATIVESEQ_INCLUDED_

// 6.5 on real peripheral events (no force): masking, priority, threshold, CLINT outputs.
// PLIC ids: 1 UART, 2 GPIO, 3-4 SPI, 5 I2C, 6/8 timer overflow, 7/9 timer compare.
class SubsystemIrqNativeSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemIrqNativeSeq)

  virtual pin_if pin_vif;
  bit [31:0]     ub, gb, sb, ib, tb, cb, plic_ip_a, plic_cc_a;
  int unsigned   maxp;
  int unsigned   prio[10];
  int unsigned   order[$];
  bit [31:0]     grp[8] = '{32'h002, 32'h004, 32'h018, 32'h020, 32'h040, 32'h080, 32'h100, 32'h200};
  string         gname[8] = '{"UART", "GPIO", "SPI", "I2C", "T0_OVF", "T0_CMP", "T1_OVF", "T1_CMP"};

  function new(string name = "SubsystemIrqNativeSeq");
    super.new(name);
  endfunction : new

  function bit irq_high(output bit [3:0] id);
    bit v, ok;
    ok = read_irq(v, id);
    return ok && v;
  endfunction : irq_high

  function bit irq_low();
    bit       v, ok;
    bit [3:0] id;
    ok = read_irq(v, id);
    return ok && !v;
  endfunction : irq_low

  // raise the real peripheral event for group g
  task fire(int g);
    bit [31:0] st, base;
    case (g)
      0: wr32(ub + 32'h04, 32'h2);
      1: begin
           wr32(gb + 32'h004, 32'h3);  wr32(gb + 32'h008, 32'h0);
           wr32(gb + 32'h080, 32'hFFFF_FFFF);
           pin_vif.gpio_in[0] = 1'b0;  #1us;
           wr32(gb + 32'h580, 32'h1);  wr32(gb + 32'h380, 32'h1);
           pin_vif.gpio_in[0] = 1'b1;  #1us;
         end
      2: begin
           wr32(sb + 32'h04, 32'h2);   wr32(sb + 32'h24, 32'h8000_0000);
           wr32(sb + 32'h08, 32'h0);   wr32(sb + 32'h0C, 32'h0);
           wr32(sb + 32'h10, 32'h0020_0000);  wr32(sb + 32'h14, 32'h0);
           wr32(sb + 32'h18, 32'hA5C3_1E7F);
           wr32(sb + 32'h00, 32'h0000_0102);  #20us;
           wr32(sb + 32'h00, 32'h0000_0101);  #20us;
         end
      3: begin
           wr32(ib + 32'h00, 32'd4);   wr32(ib + 32'h04, 32'hC0);
           wr32(ib + 32'h10, 32'h50);  wr32(ib + 32'h14, 32'h90);
           for (int n = 0; n < 4; n++) rd32(ib + 32'h0C, st);
           for (int n = 0; n < 3000; n++) begin rd32(ib + 32'h0C, st); if (!st[1]) break; end
         end
      default: begin                      // timers: g = 4,5 (T0) and 6,7 (T1); even = overflow
           base = tb + ((g >= 6) ? 32'h10 : 32'h0);
           wr32(base + 32'h4, 32'h0);
           wr32(base + 32'h8, (g % 2 == 0) ? 32'h0 : 32'd40);   // compare first: it resets the counter
           wr32(base + 32'h0, (g % 2 == 0) ? 32'hFFFF_FFF0 : 32'h0);
           wr32(base + 32'h4, 32'h1);  #2us;
           wr32(base + 32'h4, 32'h0);
         end
    endcase
    settle();
  endtask : fire

  // remove the cause; the PLIC pending bit stays until claimed
  task quiet(int g);
    bit [31:0] d, base;
    case (g)
      0: wr32(ub + 32'h04, 32'h0);
      1: begin
           wr32(gb + 32'h380, 32'h0);  pin_vif.gpio_in[0] = 1'b0;  #1us;
           wr32(gb + 32'h580, 32'h1);  #1us;
         end
      2: begin
           rd32(sb + 32'h20, d);  rd32(sb + 32'h28, d);
           wr32(sb + 32'h24, 32'h0);  wr32(sb + 32'h00, 32'h0000_0010);
         end
      3: begin
           wr32(ib + 32'h14, 32'h41);  #20us;
           wr32(ib + 32'h14, 32'h01);  wr32(ib + 32'h04, 32'h0);
         end
      default: begin
           base = tb + ((g >= 6) ? 32'h10 : 32'h0);
           wr32(base + 32'h0, 32'h0);  wr32(base + 32'h8, 32'h0);
         end
    endcase
    settle();
  endtask : quiet

  task claim_all(output bit [31:0] got);
    bit [31:0] c;
    got = 0;
    order.delete();
    for (int n = 0; n < 16; n++) begin
      rd32(plic_cc_a, c);
      if (c == 0 || c > 9) break;
      got[c[3:0]] = 1'b1;
      order.push_back(c);
      wr32(plic_cc_a, c);
    end
  endtask : claim_all

  task pend_all();
    plic_ie(32'h0);
    for (int g = 0; g < 8; g++) begin fire(g); quiet(g); end
  endtask : pend_all

  task check_masking();
    bit [31:0] ip, got;
    bit [3:0]  id;
    for (int g = 0; g < 8; g++) begin
      plic_ie(32'h0);
      fire(g);
      quiet(g);
      rd32(plic_ip_a, ip);
      result("TP-6.5-04", (ip & grp[g]) == grp[g] && irq_low(),
             $sformatf("%s masked: pending=0x%03h and no interrupt output", gname[g], ip[9:0]));
      plic_ie(grp[g]);  settle();
      result("TP-6.5-04", irq_high(id) && grp[g][id], $sformatf("%s enabled: interrupt output, id=%0d", gname[g], id));
      claim_all(got);
      settle();
      result("TP-6.5-04", got == grp[g] && irq_low(),
             $sformatf("%s claimed mask 0x%03h (want 0x%03h), output then low", gname[g], got[9:0], grp[g][9:0]));
    end
  endtask : check_masking

  task check_priority(bit reverse);
    bit [31:0] got;
    bit        ok;
    for (int i = 1; i <= 9; i++) begin
      prio[i] = 1 + ((reverse ? 9 - i : i - 1) % maxp);
      plic_prio(i, prio[i]);
    end
    pend_all();
    plic_ie(32'h3FE);  settle();
    claim_all(got);
    ok = (got == 32'h3FE) && (order.size() == 9);
    for (int k = 1; k < order.size(); k++)
      if (prio[order[k]] > prio[order[k-1]]) ok = 0;
    result("TP-6.5-05", ok, $sformatf("claim order %p follows priority %p", order, prio));
  endtask : check_priority

  task check_threshold();
    bit [31:0]   low_mask, got;
    bit [3:0]    id;
    int unsigned t;
    t = maxp / 2;
    low_mask = 0;
    for (int i = 1; i <= 9; i++) begin
      prio[i] = 1 + ((i - 1) % maxp);
      plic_prio(i, prio[i]);
      if (prio[i] <= t) low_mask[i] = 1'b1;
    end
    pend_all();
    plic_thr(t);
    plic_ie(low_mask);  settle();
    if (low_mask != 0)
      result("TP-6.5-05", irq_low(), $sformatf("sources at or below threshold %0d are held back", t));
    plic_ie(32'h3FE);  settle();
    result("TP-6.5-05", irq_high(id) && prio[id] > t, $sformatf("source %0d above threshold %0d interrupts", id, t));
    plic_thr(maxp);  settle();
    result("TP-6.5-05", irq_low(), "threshold at maximum blocks every source");
    plic_thr(32'h0);
    claim_all(got);
  endtask : check_threshold

  function bit clint_bit(string path, int core, output bit ok);
    uvm_hdl_data_t v;
    ok = (uvm_hdl_read(path, v) != 0);
    return v[core];
  endfunction : clint_bit

  task check_clint();
    string     ipi_p, tmr_p;
    bit        ok, b;
    bit [31:0] lo, hi, d;
    ipi_p = "SubsystemHdlTop.dut.clint_ipi_o";
    tmr_p = "SubsystemHdlTop.dut.clint_timer_irq_o";
    void'($value$plusargs("IPI_PATH=%s", ipi_p));
    void'($value$plusargs("MTIP_PATH=%s", tmr_p));
    for (int core = 0; core < 2; core++) begin
      wr32(cb + 4*core, 32'h1);  settle();
      b = clint_bit(ipi_p, core, ok);
      result("TP-6.5-06", ok && b === 1'b1, $sformatf("core %0d software interrupt rises", core));
      wr32(cb + 4*core, 32'h0);  settle();
      b = clint_bit(ipi_p, core, ok);
      result("TP-6.5-06", ok && b === 1'b0, $sformatf("core %0d software interrupt clears", core));

      wr32(cb + 32'h4004 + 8*core, 32'hFFFF_FFFF);  settle();
      b = clint_bit(tmr_p, core, ok);
      result("TP-6.5-06", ok && b === 1'b0, $sformatf("core %0d timer interrupt low before compare", core));
      rd32(cb + 32'hBFF8, lo);  rd32(cb + 32'hBFFC, hi);
      wr32(cb + 32'h4000 + 8*core, lo + 32'd8);
      wr32(cb + 32'h4004 + 8*core, hi);
      b = 0;
      for (int n = 0; n < 500 && b !== 1'b1; n++) begin
        rd32(cb + 32'hBFF8, d);
        b = clint_bit(tmr_p, core, ok);
      end
      result("TP-6.5-06", ok && b === 1'b1, $sformatf("core %0d timer interrupt rises at compare", core));
      wr32(cb + 32'h4004 + 8*core, 32'hFFFF_FFFF);
      wr32(cb + 32'h4000 + 8*core, 32'hFFFF_FFFF);
    end
  endtask : check_clint

  task body();
    bit [31:0] d, got;
    import subsystem_addr_map_pkg::*;
    init_common();
    check_capture();
    if (!cap_ok) begin result("TP-6.5-04", 1'b0, "read-data capture not verified"); summary(); return; end
    ub = UART_R.lo;  gb = GPIO_R.lo;  sb = SPI_R.lo;  ib = I2C_R.lo;
    tb = TIMER_R.lo; cb = CLINT_R.lo;
    plic_ip_a = PLIC_R.lo + PLIC_IP;
    plic_cc_a = PLIC_R.lo + PLIC_CC;
    if (!uvm_config_db#(virtual pin_if)::get(p_sequencer, "", "pin_vif", pin_vif))
      `uvm_fatal("IRQN", "pin_vif not found in config_db")
    pin_vif.gpio_in[0] = 1'b0;

    plic_quiesce();
    plic_prio(1, 32'hFFFF_FFFF);               // find the implemented priority width
    rd32(PLIC_R.lo + PLIC_PRIO0 + 4, d);
    maxp = d;
    if (maxp == 0 || maxp > 255) begin result("TP-6.5-05", 1'b0, $sformatf("unexpected max priority 0x%08h", d)); summary(); return; end
    for (int i = 1; i <= 9; i++) plic_prio(i, 32'h1);
    plic_ie(32'h3FE);
    claim_all(got);                            // drop anything already pending

    check_masking();
    check_priority(1'b0);
    check_priority(1'b1);
    check_threshold();
    plic_quiesce();
    check_clint();
    summary();
  endtask : body

endclass : SubsystemIrqNativeSeq

`endif
