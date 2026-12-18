`ifndef SUBSYSTEMSTRESSSEQ_INCLUDED_
`define SUBSYSTEMSTRESSSEQ_INCLUDED_

// 6.8 stress: parallel random writes and reads with PLIC sources 1..9
// (1 UART, 2 GPIO, 3-4 SPI, 5 I2C, 6-9 timers). CLINT does not go through the PLIC.
//   +STRESS_N=<count>  total writes + reads (default 10000)
// Register offsets follow SubsystemUseCaseSeq.
class SubsystemStressSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemStressSeq)

  string       name_q[$];
  bit [31:0]   addr_q[$], mask_q[$], shadow[$];
  semaphore    lk[$];                  // one per register: never read and write the same one at once
  bit [31:0]   plic_cc, plic_spare, ub, gb, sb, ib, tb;
  int unsigned seen[10];               // claims per PLIC source id
  virtual pin_if pin_vif;
  int unsigned n_ops = 10000, n_wr, n_rd, n_bad, n_irq, n_irq_bad;
  bit          traffic_done;

  function new(string name = "SubsystemStressSeq");
    super.new(name);
  endfunction : new

  function void add(string n, bit [31:0] a, bit [31:0] m);
    semaphore s;
    s = new(1);
    name_q.push_back(n);  addr_q.push_back(a);  mask_q.push_back(m);
    shadow.push_back(32'h0);  lk.push_back(s);
  endfunction : add

  function void build_regs();
    bit [31:0] a, m;
    import subsystem_addr_map_pkg::*;
    plic_cc    = PLIC_R.lo + PLIC_CC;
    plic_spare = PLIC_R.lo + 32'h008;  // priority of source 0 (tied low)
    add("UART_LCR",     UART_R.lo  + 32'h0C,   32'h0000_007F);
    add("GPIO_OUT",     GPIO_R.lo  + 32'h180,  32'hFFFF_FFFF);
    add("SPI_CLKDIV",   SPI_R.lo   + 32'h04,   32'h0000_00FF);
    add("PLIC_PRIO0",  plic_spare,            32'h0000_0001);
    add("CLINT_MTCMPL", CLINT_R.lo + 32'h4000, 32'hFFFF_FFFF);
    add("I2C_PRESC",    I2C_R.lo,              32'h0000_FFFF);
    add("TIMER_T0_CMP", TIMER_R.lo + 32'h08,   32'hFFFF_FFFF);
    ub = UART_R.lo;   gb = GPIO_R.lo;   sb = SPI_R.lo;
    ib = I2C_R.lo;    tb = TIMER_R.lo;
  endfunction : build_regs

  task do_write(int unsigned i);
    bit [31:0] p;
    lk[i].get(1);
    p = $urandom() & mask_q[i];
    wr32(addr_q[i], p);
    if (last_bresp != 2'b00) begin
      n_bad++;
      `uvm_error("STRESS", $sformatf("%s write response %0d", name_q[i], last_bresp))
    end
    shadow[i] = p;
    n_wr++;
    lk[i].put(1);
  endtask : do_write

  task do_read(int unsigned i);
    bit [31:0] d;
    lk[i].get(1);
    rd32(addr_q[i], d);
    if ((d & mask_q[i]) !== shadow[i]) begin
      n_bad++;
      `uvm_error("STRESS", $sformatf("%s read 0x%08h expected 0x%08h", name_q[i], d & mask_q[i], shadow[i]))
    end
    n_rd++;
    lk[i].put(1);
  endtask : do_read

  function int unsigned reg_idx(string n);
    foreach (name_q[i]) if (name_q[i] == n) return i;
    `uvm_fatal("STRESS", {"register not found: ", n})
    return 0;
  endfunction : reg_idx

  function int unsigned pick();        // a register not busy with an interrupt round
    int unsigned i;
    do i = $urandom_range(addr_q.size() - 1);
    while (lk[i].try_get(1) == 0);
    lk[i].put(1);
    return i;
  endfunction : pick

  // the PLIC output must show one of the sources in this group
  task check_irq(string who, bit [31:0] mask);
    bit       v, ok;
    bit [3:0] id;
    ok = read_irq(v, id);
    if (!ok || !v || !mask[id]) begin
      n_irq_bad++;
      `uvm_error("STRESS", $sformatf("%s: irq=%0b id=%0d, expected a source in mask 0x%03h", who, v, id, mask))
    end
  endtask : check_irq

  // call only after the source has been cleared
  task claim_all(string who, bit [31:0] mask);
    bit [31:0] c;
    for (int n = 0; n < 8; n++) begin
      rd32(plic_cc, c);
      if (c == 0) break;
      if (c > 9 || !mask[c[3:0]]) begin
        n_irq_bad++;
        `uvm_error("STRESS", $sformatf("%s: unexpected claim id %0d", who, c))
      end else begin
        seen[c]++;
        `uvm_info("STRESS_IRQ", $sformatf("%s claimed source %0d", who, c), UVM_LOW)
      end
      wr32(plic_cc, c);
    end
    n_irq++;
  endtask : claim_all

  task irq_uart();
    plic_ie(32'h002);
    wr32(ub + 32'h04, 32'h2);  settle();
    check_irq("UART", 32'h002);
    wr32(ub + 32'h04, 32'h0);
    claim_all("UART", 32'h002);
  endtask : irq_uart

  task irq_gpio();
    plic_ie(32'h004);
    wr32(gb + 32'h004, 32'h3);                   // hold the line until cleared
    wr32(gb + 32'h008, 32'h0);                   // pin 0 input
    wr32(gb + 32'h080, 32'hFFFF_FFFF);
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    wr32(gb + 32'h580, 32'h1);
    wr32(gb + 32'h380, 32'h1);                   // rising edge enable
    pin_vif.gpio_in[0] = 1'b1;  #1us;
    check_irq("GPIO", 32'h004);
    wr32(gb + 32'h380, 32'h0);
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    wr32(gb + 32'h580, 32'h1);  #1us;
    claim_all("GPIO", 32'h004);
  endtask : irq_gpio

  task irq_spi();
    int unsigned r;
    bit [31:0]   d;
    r = reg_idx("SPI_CLKDIV");
    lk[r].get(1);                                // traffic keeps off CLKDIV meanwhile
    plic_ie(32'h018);
    wr32(sb + 32'h04, 32'h2);
    wr32(sb + 32'h24, 32'h8000_0000);
    wr32(sb + 32'h08, 32'h0);  wr32(sb + 32'h0C, 32'h0);
    wr32(sb + 32'h10, 32'h0020_0000);  wr32(sb + 32'h14, 32'h0);
    wr32(sb + 32'h18, 32'hA5C3_1E7F);
    wr32(sb + 32'h00, 32'h0000_0102);  #20us;    // write transfer
    wr32(sb + 32'h00, 32'h0000_0101);  #20us;    // read transfer
    check_irq("SPI", 32'h018);
    rd32(sb + 32'h20, d);
    rd32(sb + 32'h28, d);
    wr32(sb + 32'h24, 32'h0);
    claim_all("SPI", 32'h018);
    wr32(sb + 32'h00, 32'h0000_0010);            // soft reset
    wr32(sb + 32'h04, shadow[r]);
    lk[r].put(1);
  endtask : irq_spi

  task irq_i2c();
    int unsigned r;
    bit [31:0]   st;
    r = reg_idx("I2C_PRESC");
    lk[r].get(1);
    plic_ie(32'h020);
    wr32(ib + 32'h00, 32'd4);
    wr32(ib + 32'h04, 32'hC0);
    wr32(ib + 32'h10, 32'h50);
    wr32(ib + 32'h14, 32'h90);                   // start + write, no slave
    for (int n = 0; n < 4; n++) rd32(ib + 32'h0C, st);
    for (int n = 0; n < 3000; n++) begin
      rd32(ib + 32'h0C, st);
      if (!st[1]) break;
    end
    check_irq("I2C", 32'h020);
    wr32(ib + 32'h14, 32'h41);  #20us;           // stop + clear interrupt
    wr32(ib + 32'h14, 32'h01);
    claim_all("I2C", 32'h020);
    wr32(ib + 32'h04, 32'h0);
    wr32(ib + 32'h00, shadow[r]);
    lk[r].put(1);
  endtask : irq_i2c

  // ev 0 = compare match, ev 1 = overflow
  task irq_timer(int t, int ev);
    int unsigned r;
    bit [31:0]   base;
    string       who;
    base = tb + t * 16;
    who  = $sformatf("TIMER%0d %s", t, ev ? "overflow" : "compare");
    r = reg_idx("TIMER_T0_CMP");
    if (t == 0) lk[r].get(1);
    plic_ie(32'h3C0);
    wr32(base + 32'h4, 32'h0);
    wr32(base + 32'h8, ev ? 32'h0 : 32'd40);
    wr32(base + 32'h0, ev ? 32'hFFFF_FFF0 : 32'h0);
    wr32(base + 32'h4, 32'h1);  #2us;
    wr32(base + 32'h4, 32'h0);
    check_irq(who, 32'h3C0);
    claim_all(who, 32'h3C0);
    wr32(base + 32'h0, 32'h0);
    wr32(base + 32'h8, (t == 0) ? shadow[r] : 32'h0);
    if (t == 0) lk[r].put(1);
  endtask : irq_timer

  task irq_traffic();
    do begin
      irq_uart();
      irq_gpio();
      irq_spi();
      irq_i2c();
      for (int t = 0; t < 2; t++)
        for (int ev = 0; ev < 2; ev++) irq_timer(t, ev);
    end while (!traffic_done);
  endtask : irq_traffic

  task watchdog();
    int unsigned last;
    forever begin
      last = n_wr + n_rd + n_irq;
      #500us;
      if (n_wr + n_rd + n_irq == last)
        `uvm_fatal("STRESS_HANG", $sformatf("no progress in 500 us (writes=%0d reads=%0d irq rounds=%0d)", n_wr, n_rd, n_irq))
    end
  endtask : watchdog

  task body();
    int unsigned n_half;

    init_common();
    check_capture();
    if (!cap_ok) begin result("TP-6.8-02", 1'b0, "read-data capture not verified"); summary(); return; end
    void'($value$plusargs("STRESS_N=%d", n_ops));
    n_half = n_ops / 2;
    build_regs();
    if (!uvm_config_db#(virtual pin_if)::get(p_sequencer, "", "pin_vif", pin_vif))
      `uvm_fatal("STRESS", "pin_vif not found in config_db")
    pin_vif.gpio_in[0] = 1'b0;

    plic_quiesce();
    for (int i = 1; i <= 9; i++) plic_prio(i, 32'h1);
    plic_thr(32'h0);
    plic_ie(32'h3FE);
    for (int n = 0; n < 16; n++) begin         // drop anything already pending
      bit [31:0] c;
      rd32(plic_cc, c);
      if (c == 0) break;
      wr32(plic_cc, c);
    end

    foreach (addr_q[i]) do_write(i);   // known starting values

    fork
      begin
        fork
          begin
            fork
              repeat (n_half) do_write(pick());
              repeat (n_half) do_read(pick());
            join
            traffic_done = 1;
          end
          irq_traffic();
        join
      end
      watchdog();
    join_any
    disable fork;

    foreach (addr_q[i]) do_read(i);    // final state check
    plic_quiesce();

    result("TP-6.8-02", n_bad == 0, $sformatf("%0d writes, %0d reads, %0d bad", n_wr, n_rd, n_bad));
    result("TP-6.8-03", n_irq > 0 && n_irq_bad == 0, $sformatf("%0d interrupt rounds, %0d bad", n_irq, n_irq_bad));
    for (int i = 1; i <= 9; i++)
      result($sformatf("TP-6.8-03.%0d", i), seen[i] > 0, $sformatf("PLIC source %0d claimed %0d times", i, seen[i]));
    summary();
  endtask : body

endclass : SubsystemStressSeq

`endif
