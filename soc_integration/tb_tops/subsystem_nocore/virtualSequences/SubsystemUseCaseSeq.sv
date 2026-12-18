`ifndef SUBSYSTEMUSECASESEQ_INCLUDED_
`define SUBSYSTEMUSECASESEQ_INCLUDED_

// SoC-level use cases that need no external VIP: UART internal loopback, UART interrupt status,
// Timer count/compare/overflow, GPIO output set/clear/toggle (register readback), CLINT MSIP and MTIME.
// SPI, I2C, GPIO pin input and UART error injection need peripheral VIPs and are NOT covered here.
class SubsystemUseCaseSeq extends SubsystemRegBaseSeq;
  `uvm_object_utils(SubsystemUseCaseSeq)

  localparam bit [31:0] UB = 32'h3000_0000, GB = 32'h3000_1000, TB = 32'h3000_4000, CB = 32'h3001_0000;

  virtual pin_if pin_vif;
  virtual irq_if irq_vif;
  function void get_vifs();
    if (pin_vif == null && !uvm_config_db#(virtual pin_if)::get(p_sequencer, "", "pin_vif", pin_vif))
      `uvm_fatal("UC_VIF", "pin_vif not found in config_db")
    if (irq_vif == null && !uvm_config_db#(virtual irq_if)::get(p_sequencer, "", "irq_vif", irq_vif))
      `uvm_fatal("UC_VIF", "irq_vif not found in config_db")
  endfunction

  function new(string name = "SubsystemUseCaseSeq");
    super.new(name);
  endfunction

  task uart_setup(bit [7:0] lcr, bit [7:0] mcr);
    wrc(UB + 32'h0C, 32'h80);
    wrc(UB + 32'h00, 32'd4);          // DLL
    wrc(UB + 32'h04, 32'd0);          // DLM
    wrc(UB + 32'h0C, lcr);
    wrc(UB + 32'h08, 32'h07);         // FCR: FIFO enable, reset both, trigger level 1
    wrc(UB + 32'h10, mcr);
  endtask

  task poll_dr(output bit ok, output bit [31:0] lsr);
    ok = 0;
    for (int n = 0; n < 4000 && !ok; n++) begin
      rdc(UB + 32'h14, lsr);
      if (lsr[0]) ok = 1;
    end
  endtask

  // UC 6.4-01: TX -> RX through MCR loopback for every word length / parity / stop combination
  task uc_uart_loopback();
    bit [31:0] v, lsr;
    bit        ok;
    bit [7:0]  lcr, dat, exp;
    uart_setup(8'h03, 8'h10);
    for (int wl = 0; wl < 4; wl++)
    for (int pa = 0; pa < 3; pa++)
    for (int sb = 0; sb < 2; sb++) begin
      lcr = {3'b000, (pa == 2), (pa != 0), (sb == 1), 2'(wl)};
      wrc(UB + 32'h0C, lcr);
      for (int k = 0; k < 2; k++) begin
        dat = (k == 0) ? 8'hA5 : 8'h5A;
        wrc(UB + 32'h00, dat);
        poll_dr(ok, lsr);
        bchk(ok, "UC_FAIL", $sformatf("UART loopback timeout: wl=%0d parity=%0d stop=%0d", wl, pa, sb));
        if (ok) begin
          bchk(lsr[4:1] == 0, "UC_FAIL", $sformatf("UART loopback LSR error bits 0x%02h (wl=%0d pa=%0d sb=%0d)", lsr[7:0], wl, pa, sb));
          rdc(UB + 32'h00, v);
          exp = dat & (8'hFF >> (3 - wl));
          bchk(v[7:0] == exp, "UC_FAIL", $sformatf("UART loopback sent 0x%02h got 0x%02h (wl=%0d pa=%0d sb=%0d)", exp, v[7:0], wl, pa, sb));
        end
      end
    end
    wrc(UB + 32'h10, 0);  wrc(UB + 32'h0C, 0);  wrc(UB + 32'h08, 0);
  endtask

  // UC 6.4-02: interrupt identification register after receive and THR-empty events
  task uc_uart_irq();
    bit [31:0] v, lsr;
    bit        ok, pend;
    bit [2:0]  id;
    uart_setup(8'h03, 8'h10);
    wrc(UB + 32'h04, 32'h01);                 // IER: data ready
    wrc(UB + 32'h00, 32'h3C);
    poll_dr(ok, lsr);
    bchk(ok, "UC_FAIL", "UART irq: no data received");
    // wait for the receive interrupt (RDA expected; this RTL may raise character timeout instead)
    pend = 0;
    for (int n = 0; n < 600 && !pend; n++) begin
      rdc(UB + 32'h08, v);
      pend = (v[0] == 0);
    end
    id = v[3:1];
    if (!pend)
      bchk(0, "UC_FAIL", $sformatf("UART ISR never showed a receive interrupt, last read 0x%02h", v[7:0]));
    else if (id == 3'b010)
      bchk(1, "UC_FAIL", "");
    else if (id == 3'b110 && $test$plusargs("UART_RDA_KNOWN"))
      `uvm_warning("UC_FINDING", $sformatf("UART: one char at trigger level 1 gave timeout (ISR 0x%02h), expected RDA (0xC4). Known RTL finding.", v[7:0]))
    else
      bchk(0, "UC_FAIL", $sformatf("UART ISR expected RDA (id 010), got id %b (ISR 0x%02h)", id, v[7:0]));
    rdc(UB + 32'h00, v);
    bchk(v[7:0] == 8'h3C, "UC_FAIL", $sformatf("UART irq test data 0x%02h", v[7:0]));
    rdc(UB + 32'h08, v);
    bchk(v[0] == 1, "UC_FAIL", $sformatf("UART ISR should be idle after RHR read, read 0x%02h", v[7:0]));
    wrc(UB + 32'h04, 32'h02);                 // IER: THR empty
    rdc(UB + 32'h08, v);
    bchk(v[0] == 0 && v[3:1] == 3'b001, "UC_FAIL", $sformatf("UART ISR expected THR-empty pending, read 0x%02h", v[7:0]));
    wrc(UB + 32'h04, 0);  wrc(UB + 32'h10, 0);  wrc(UB + 32'h08, 0);
  endtask

  // UC 6.4-04: count, compare match (counter wraps to 0), overflow, prescaler - both timers
  task uc_timer();
    bit [31:0] tb, t1, t2, v, prev;
    bit        wrapped;
    for (int id = 0; id < 2; id++) begin
      tb = TB + id * 16;
      wrc(tb + 8, 32'h0001_0000);  wrc(tb + 4, 1);
      rdc(tb + 0, t1);  rdc(tb + 0, t2);
      bchk(t2 > t1, "UC_FAIL", $sformatf("timer%0d not counting: %0d then %0d", id, t1, t2));
      wrc(tb + 4, 0);
      // compare match: counter must never exceed CMP and must wrap
      wrc(tb + 8, 32'd40);  wrc(tb + 4, 1);
      wrapped = 0;  prev = 0;
      for (int n = 0; n < 30; n++) begin
        rdc(tb + 0, v);
        bchk(v <= 40, "UC_FAIL", $sformatf("timer%0d count %0d above CMP 40", id, v));
        if (v < prev) wrapped = 1;
        prev = v;
      end
      bchk(wrapped, "UC_FAIL", $sformatf("timer%0d never wrapped at compare match", id));
      wrc(tb + 4, 0);  wrc(tb + 8, 0);
      // overflow: starts just below max, must wrap to a small value
      wrc(tb + 0, 32'hFFFF_FFF0);  wrc(tb + 4, 1);
      wrapped = 0;
      for (int n = 0; n < 10; n++) begin rdc(tb + 0, v); if (v < 32'h0000_1000) wrapped = 1; end
      bchk(wrapped, "UC_FAIL", $sformatf("timer%0d did not overflow to a small value", id));
      wrc(tb + 4, 0);  wrc(tb + 0, 0);
      // prescaler 3 still counts
      wrc(tb + 4, 1 | (3 << 3));
      for (int n = 0; n < 20; n++) rdc(tb + 0, v);
      bchk(v > 0, "UC_FAIL", $sformatf("timer%0d with prescaler 3 did not count", id));
      wrc(tb + 4, 0);  wrc(tb + 0, 0);
    end
  endtask

  // UC 6.4-05: output set / clear / toggle observed through GPIO_OUT (pad-level check needs the pins wired)
  task uc_gpio();
    bit [31:0] v;
    wrc(GB + 32'h008, 32'h0000_0001);     // pin 0: active output
    wrc(GB + 32'h080, 32'hFFFF_FFFF);
    wrc(GB + 32'h180, 32'h1);              rdc(GB + 32'h180, v);  bchk(v == 32'h1, "UC_FAIL", $sformatf("GPIO OUT write: read 0x%08h", v));
    wrc(GB + 32'h200, 32'h2);              rdc(GB + 32'h180, v);  bchk(v == 32'h3, "UC_FAIL", $sformatf("GPIO SET: expected 0x3 read 0x%08h", v));
    wrc(GB + 32'h280, 32'h1);              rdc(GB + 32'h180, v);  bchk(v == 32'h2, "UC_FAIL", $sformatf("GPIO CLEAR: expected 0x2 read 0x%08h", v));
    wrc(GB + 32'h300, 32'h3);              rdc(GB + 32'h180, v);  bchk(v == 32'h1, "UC_FAIL", $sformatf("GPIO TOGGLE: expected 0x1 read 0x%08h", v));
    wrc(GB + 32'h180, 0);  wrc(GB + 32'h008, 0);  wrc(GB + 32'h080, 0);
  endtask

  // UC 6.4-10: MSIP read-back and MTIME advancing (interrupt outputs are checked by the 6.5/6.6 tests)
  task uc_clint();
    bit [31:0] v, t1, t2;
    wrc(CB + 32'h0, 1);  rdc(CB + 32'h0, v);  bchk(v == 1, "UC_FAIL", $sformatf("MSIP0 read 0x%08h", v));
    wrc(CB + 32'h4, 1);  rdc(CB + 32'h4, v);  bchk(v == 1, "UC_FAIL", $sformatf("MSIP1 read 0x%08h", v));
    wrc(CB + 32'h0, 0);  wrc(CB + 32'h4, 0);
    rdc(CB + 32'hBFF8, t1);
    for (int n = 0; n < 40; n++) rdc(CB + 32'h4000, v);
    rdc(CB + 32'hBFF8, t2);
    bchk(t2 >= t1, "UC_FAIL", $sformatf("MTIME went backwards: %0d -> %0d", t1, t2));
    if (t2 == t1) `uvm_warning("UC_NOTE", "MTIME did not advance (RTC tick may be slower than the test); record in Comments")
  endtask

  // UC 6.4-10 (outputs): make clint_ipi and clint_timer_irq rise on both cores
  task uc_clint_irq();
    bit [31:0] lo, hi, v;
    wrc(CB + 32'h0, 1);  wrc(CB + 32'h4, 1);
    for (int n = 0; n < 5; n++) rdc(CB + 32'h0, v);
    wrc(CB + 32'h0, 0);  wrc(CB + 32'h4, 0);
    for (int core = 0; core < 2; core++) begin
      rdc(CB + 32'hBFF8, lo);  rdc(CB + 32'hBFFC, hi);
      wrc(CB + 32'h4004 + core*8, 32'hFFFF_FFFF);     // high word first, so no early match
      wrc(CB + 32'h4000 + core*8, lo + 32'd8);
      wrc(CB + 32'h4004 + core*8, hi);
      for (int n = 0; n < 120; n++) rdc(CB + 32'hBFF8, v);
      wrc(CB + 32'h4004 + core*8, 32'hFFFF_FFFF);     // restore: never fires
      wrc(CB + 32'h4000 + core*8, 32'hFFFF_FFFF);
    end
  endtask

  // info-only probe: characters needed before a receive interrupt shows (trigger level 1)
  task uc_uart_probe();
    bit [31:0] v, lsr;
    bit        pend;
    int        k;
    int        cnts[3] = '{1, 2, 4};
    foreach (cnts[i]) begin
      uart_setup(8'h03, 8'h10);
      wrc(UB + 32'h04, 32'h01);
      for (int c = 0; c < cnts[i]; c++) wrc(UB + 32'h00, 32'h41 + c);
      pend = 0;
      for (k = 0; k < 600 && !pend; k++) begin
        rdc(UB + 32'h08, v);
        pend = (v[0] == 0);
      end
      `uvm_info("UC_PROBE", $sformatf("chars sent=%0d: first interrupt after %0d ISR reads, ISR=0x%02h (id %b)", cnts[i], k, v[7:0], v[3:1]), UVM_LOW)
      rdc(UB + 32'h14, lsr);
      for (int c = 0; c < cnts[i]; c++) rdc(UB + 32'h00, v);
      wrc(UB + 32'h04, 0);  wrc(UB + 32'h10, 0);  wrc(UB + 32'h08, 0);
    end
  endtask

  // UC 6.4-05 pad outputs, 6.4-06 input edge/level interrupts, GPIO source of 6.5 (pin 0)
  task uc_gpio_pins();
    bit [31:0] v;
    get_vifs();
    wrc(GB + 32'h004, 32'h3);              // CFG: hold interrupt lines until cleared
    wrc(GB + 32'h008, 32'h0);              // pin 0 input only
    wrc(GB + 32'h080, 32'hFFFF_FFFF);      // enable sampling
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    // rising edge
    wrc(GB + 32'h380, 32'h1);
    pin_vif.gpio_in[0] = 1'b1;  #1us;
    rdc(GB + 32'h100, v);  bchk(v[0] == 1, "UC_FAIL", $sformatf("GPIO_IN bit0 expected 1, read 0x%08h", v));
    rdc(GB + 32'h600, v);  bchk(v[0] == 1, "UC_FAIL", $sformatf("RISE_STATUS bit0 expected 1, read 0x%08h", v));
    bchk(irq_vif.intr_src[2] === 1'b1, "UC_FAIL", "GPIO source (intr_src[2]) did not rise on rising edge");
    wrc(GB + 32'h580, 32'h1);  #1us;
    rdc(GB + 32'h600, v);  bchk(v[0] == 0, "UC_FAIL", $sformatf("RISE_STATUS bit0 not cleared, read 0x%08h", v));
    bchk(irq_vif.intr_src[2] === 1'b0, "UC_FAIL", "GPIO source still high after clear (rise)");
    wrc(GB + 32'h380, 32'h0);
    // falling edge
    wrc(GB + 32'h400, 32'h1);
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    rdc(GB + 32'h680, v);  bchk(v[0] == 1, "UC_FAIL", $sformatf("FALL_STATUS bit0 expected 1, read 0x%08h", v));
    bchk(irq_vif.intr_src[2] === 1'b1, "UC_FAIL", "GPIO source did not rise on falling edge");
    wrc(GB + 32'h580, 32'h1);  #1us;
    rdc(GB + 32'h680, v);  bchk(v[0] == 0, "UC_FAIL", $sformatf("FALL_STATUS bit0 not cleared, read 0x%08h", v));
    wrc(GB + 32'h400, 32'h0);
    // level high
    wrc(GB + 32'h480, 32'h1);
    pin_vif.gpio_in[0] = 1'b1;  #1us;
    rdc(GB + 32'h700, v);  bchk(v[0] == 1, "UC_FAIL", $sformatf("LVLH_STATUS bit0 expected 1, read 0x%08h", v));
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    wrc(GB + 32'h580, 32'h1);  #1us;
    rdc(GB + 32'h700, v);  bchk(v[0] == 0, "UC_FAIL", $sformatf("LVLH_STATUS bit0 not cleared, read 0x%08h", v));
    wrc(GB + 32'h480, 32'h0);
    // level low
    pin_vif.gpio_in[0] = 1'b1;  #1us;
    wrc(GB + 32'h500, 32'h1);
    pin_vif.gpio_in[0] = 1'b0;  #1us;
    rdc(GB + 32'h780, v);  bchk(v[0] == 1, "UC_FAIL", $sformatf("LVLL_STATUS bit0 expected 1, read 0x%08h", v));
    pin_vif.gpio_in[0] = 1'b1;  #1us;
    wrc(GB + 32'h580, 32'h1);  #1us;
    rdc(GB + 32'h780, v);  bchk(v[0] == 0, "UC_FAIL", $sformatf("LVLL_STATUS bit0 not cleared, read 0x%08h", v));
    wrc(GB + 32'h500, 32'h0);
    pin_vif.gpio_in[0] = 1'b0;
    // pad outputs, pin 0 active output
    wrc(GB + 32'h008, 32'h1);
    wrc(GB + 32'h180, 32'h1);  #1us;  bchk(pin_vif.gpio_out[0] === 1'b1, "UC_FAIL", "pad: OUT=1 did not drive pin 0 high");
    wrc(GB + 32'h280, 32'h1);  #1us;  bchk(pin_vif.gpio_out[0] === 1'b0, "UC_FAIL", "pad: CLEAR did not drive pin 0 low");
    wrc(GB + 32'h200, 32'h1);  #1us;  bchk(pin_vif.gpio_out[0] === 1'b1, "UC_FAIL", "pad: SET did not drive pin 0 high");
    wrc(GB + 32'h300, 32'h1);  #1us;  bchk(pin_vif.gpio_out[0] === 1'b0, "UC_FAIL", "pad: TOGGLE did not flip pin 0");
    wrc(GB + 32'h180, 32'h0);  wrc(GB + 32'h008, 32'h0);  wrc(GB + 32'h080, 32'h0);  wrc(GB + 32'h004, 32'h0);
  endtask

  // info-only probe: I2C start + address write on an idle bus (SDA/SCL held high, no slave)
  task uc_i2c_probe();
    bit [31:0] ib, v;
    int        k;
    get_vifs();
    ib = 32'h3000_3000;
    wrc(ib + 32'h00, 32'd4);        // prescaler
    wrc(ib + 32'h04, 32'hC0);       // core enable + interrupt enable
    wrc(ib + 32'h10, 32'h50);       // TX: address 0x28, write
    wrc(ib + 32'h14, 32'h90);       // CMD: start + write
    for (int n = 0; n < 4; n++) rdc(ib + 32'h0C, v);
    for (k = 0; k < 3000; k++) begin
      rdc(ib + 32'h0C, v);
      if (!v[1]) break;
    end
    `uvm_info("UC_I2C", $sformatf("after START+WRITE: STATUS=0x%02h (b7=%b b6=%b b5=%b b1=%b b0=%b) reads=%0d intr_src5=%b", v[7:0], v[7], v[6], v[5], v[1], v[0], k, irq_vif.intr_src[5]), UVM_LOW)
    bchk(v[7] == 1 && v[5] == 0 && v[1] == 0, "UC_FAIL", $sformatf("I2C expected NACK (RxACK=1, no arb loss, TIP=0), STATUS=0x%02h", v[7:0]));
    bchk(irq_vif.seen_rise[5] === 1'b1, "UC_FAIL", "I2C source (intr_src[5]) never rose");
    wrc(ib + 32'h14, 32'h41);       // CMD: stop + clear interrupt
    for (int n = 0; n < 400; n++) rdc(ib + 32'h0C, v);
    wrc(ib + 32'h14, 32'h01);
    wrc(ib + 32'h04, 32'h00);
    wrc(ib + 32'h00, 32'h00);
  endtask

  // info-only probe: SPI loopback transfer (MOSI looped to MISO in the top file)
  task uc_spi_probe();
    bit [31:0] sb, v, st, ints;
    bit        saw3, saw4;
    get_vifs();
    sb = 32'h3000_2000;
    saw3 = 0;  saw4 = 0;
    wrc(sb + 32'h04, 32'h2);            // CLKDIV
    wrc(sb + 32'h24, 32'h8000_0000);    // INTCFG: interrupt enable
    wrc(sb + 32'h08, 32'h0);
    wrc(sb + 32'h0C, 32'h0);
    wrc(sb + 32'h10, 32'h0020_0000);    // data length 32 (bits 23:16)
    wrc(sb + 32'h14, 32'h0);
    wrc(sb + 32'h18, 32'hA5C3_1E7F);    // TXFIFO
    wrc(sb + 32'h00, 32'h0000_0102);    // write start, CS0
    for (int k = 0; k < 400; k++) begin
      rdc(sb + 32'h00, st);
      saw3 |= irq_vif.intr_src[3];
      saw4 |= irq_vif.intr_src[4];
    end
    rdc(sb + 32'h28, ints);
    `uvm_info("UC_SPI", $sformatf("after WRITE: STATUS=0x%08h INTSTA=0x%08h saw_src3=%b saw_src4=%b", st, ints, saw3, saw4), UVM_LOW)
    wrc(sb + 32'h00, 32'h0000_0101);    // read start, CS0
    for (int k = 0; k < 400; k++) begin
      rdc(sb + 32'h00, st);
      saw3 |= irq_vif.intr_src[3];
      saw4 |= irq_vif.intr_src[4];
    end
    rdc(sb + 32'h20, v);
    rdc(sb + 32'h28, ints);
    `uvm_info("UC_SPI", $sformatf("after READ: STATUS=0x%08h RXFIFO=0x%08h INTSTA=0x%08h saw_src3=%b saw_src4=%b", st, v, ints, saw3, saw4), UVM_LOW)
    wrc(sb + 32'h24, 32'h0);
    bchk(st[0] == 1, "UC_FAIL", $sformatf("SPI controller not idle after transfers, STATUS=0x%08h", st));
    bchk(irq_vif.seen_rise[3] === 1'b1, "UC_FAIL", "SPI source 3 never rose");
    bchk(irq_vif.seen_rise[4] === 1'b1, "UC_FAIL", "SPI source 4 (end of transfer) never rose");
    wrc(sb + 32'h00, 32'h0000_0010);    // soft reset
  endtask

  // 6.8: serialized random write/readback over RW registers (GPIO, SPI, I2C, Timer)
  task uc_stress();
    bit [31:0] a_q[$], m_q[$];
    bit [31:0] exp_d[bit [31:0]], rst_d[bit [31:0]];
    string     nm_d[bit [31:0]];
    string     line, p, nm, t, rm;
    int        fd, nops, idx, n, nwr, nrd, nreg;
    bit [31:0] off, mask, rst, base, a, d, v;
    rm = "regmap.txt";  nops = 20000;
    void'($value$plusargs("REGMAP=%s", rm));
    void'($value$plusargs("STRESS_N=%d", nops));
    fd = $fopen(rm, "r");
    if (fd == 0) `uvm_fatal("UC_STRESS", $sformatf("cannot open %s", rm))
    while (!$feof(fd)) begin
      line = "";
      void'($fgets(line, fd));
      n = $sscanf(line, "%s %s %h %s %h %h", p, nm, off, t, mask, rst);
      if (n < 6 || t != "RW" || mask == 0) continue;
      p = p.toupper();
      case (p)
        "GPIO":  base = GB;
        "SPI":   base = 32'h3000_2000;
        "I2C":   base = 32'h3000_3000;
        "TIMER": base = TB;
        default: continue;
      endcase
      a_q.push_back(base + off);  m_q.push_back(mask);
      rst_d[base + off] = rst;    nm_d[base + off] = {p, ".", nm};
    end
    $fclose(fd);
    nreg = a_q.size();
    `uvm_info("UC_STRESS", $sformatf("%0d RW registers selected, %0d operations", nreg, nops), UVM_LOW)
    if (nreg == 0) `uvm_fatal("UC_STRESS", "no registers selected, check peripheral names in regmap")
    nwr = 0;  nrd = 0;
    for (int i = 0; i < nops; i++) begin
      idx = $urandom_range(nreg - 1);
      a   = a_q[idx];
      if (!exp_d.exists(a) || $urandom_range(1)) begin
        d = $urandom;  wrc(a, d);  exp_d[a] = d & m_q[idx];  nwr++;
      end else begin
        rdc(a, v);  nrd++;
        bchk(((v ^ exp_d[a]) & m_q[idx]) == 0, "UC_FAIL",
             $sformatf("STRESS %s @0x%08h expected 0x%08h read 0x%08h (mask 0x%08h)", nm_d[a], a, exp_d[a], v, m_q[idx]));
      end
    end
    foreach (exp_d[k]) wrc(k, rst_d[k]);
    wrc(GB + 32'h580, 32'hFFFF_FFFF);       // clear any pending GPIO status
    `uvm_info("UC_STRESS", $sformatf("done: %0d writes, %0d readbacks", nwr, nrd), UVM_LOW)
  endtask

  // 6.7: accesses to addresses between peripherals must get an error response
  task uc_gap();
    bit [31:0] gaps[$], outs[$];
    bit [31:0] v;
    bit [1:0]  rr, rw;
    int unsigned t0;
    t0 = SubsystemFieldCoverage::timeouts;
    gaps.push_back(32'h3000_6000);  gaps.push_back(32'h3000_8000);  gaps.push_back(32'h3000_FFFC);
    foreach (gaps[i]) begin
      rd32(gaps[i], v, rr);
      wr32(gaps[i], 32'hDEAD_BEEF, 4'hF, rw);
      `uvm_info("UC_GAP", $sformatf("0x%08h: read resp=%0d data=0x%08h, write resp=%0d", gaps[i], rr, v, rw), UVM_LOW)
      if ((rr < 2 || rw < 2) && $test$plusargs("GAP_KNOWN"))
        `uvm_warning("UC_FINDING", $sformatf("GAP 0x%08h answered read=%0d write=%0d, expected SLVERR/DECERR. Known, awaiting architect decision.", gaps[i], rr, rw))
      else begin
        bchk(rr >= 2, "UC_FAIL", $sformatf("GAP read 0x%08h answered %0d, expected SLVERR/DECERR", gaps[i], rr));
        bchk(rw >= 2, "UC_FAIL", $sformatf("GAP write 0x%08h answered %0d, expected SLVERR/DECERR", gaps[i], rw));
      end
    end
    if ($test$plusargs("GAP_OUT")) begin   // outside the bridge window: log only
      outs.push_back(32'h3001_C000);  outs.push_back(32'h3FFF_FFF0);
      foreach (outs[i]) begin
        rd32(outs[i], v, rr);
        wr32(outs[i], 32'hDEAD_BEEF, 4'hF, rw);
        `uvm_info("UC_GAP", $sformatf("outside window 0x%08h: read resp=%0d, write resp=%0d", outs[i], rr, rw), UVM_LOW)
      end
    end
    bchk(SubsystemFieldCoverage::timeouts == t0, "UC_FAIL", "GAP access hung (bus timeout)");
  endtask

  // 6.6: multi-lane byte strobes on a 32-bit RW register (SPI SPIADR)
  task uc_strobes();
    bit [31:0] a, v, exp, oldv, newv;
    bit [1:0]  rs;
    bit [3:0]  ss[$];
    if (!$value$plusargs("STROBE_ADDR=%h", a)) a = 32'h3000_200C;
    oldv = 32'h1122_3344;  newv = 32'hAABB_CCDD;
    ss.push_back(4'b0101);  ss.push_back(4'b1010);  ss.push_back(4'b0011);
    ss.push_back(4'b1100);  ss.push_back(4'b0110);  ss.push_back(4'b1001);  ss.push_back(4'b0000);
    foreach (ss[i]) begin
      wr32(a, oldv, 4'hF, rs);
      wr32(a, newv, ss[i], rs);
      bchk(rs == 0, "UC_FAIL", $sformatf("strobe write 4'b%b resp=%0d", ss[i], rs));
      rd32(a, v, rs);
      exp = oldv;
      for (int l = 0; l < 4; l++) if (ss[i][l]) exp[8*l +: 8] = newv[8*l +: 8];
      if (v != exp && $test$plusargs("STROBE_KNOWN"))
        `uvm_warning("UC_FINDING", $sformatf("STROBE 4'b%b expected 0x%08h read 0x%08h. Known, awaiting decision.", ss[i], exp, v))
      else
        bchk(v == exp, "UC_FAIL", $sformatf("STROBE 4'b%b expected 0x%08h read 0x%08h", ss[i], exp, v));
    end
    wr32(a, 32'h0, 4'hF, rs);
  endtask


  // extra 1: GPIO pins 1..31, rising/falling status and pad outputs
  task uc_gpio_allpins();
    bit [31:0] v, m;
    get_vifs();
    wrc(GB + 32'h004, 32'h3);
    wrc(GB + 32'h008, 32'h0);  wrc(GB + 32'h00C, 32'h0);
    wrc(GB + 32'h080, 32'hFFFF_FFFF);
    pin_vif.gpio_in = '0;  #1us;
    wrc(GB + 32'h580, 32'hFFFF_FFFF);
    for (int q = 1; q < 32; q++) begin
      m = 32'h1 << q;
      wrc(GB + 32'h380, m);
      pin_vif.gpio_in[q] = 1'b1;  #1us;
      rdc(GB + 32'h600, v);  bchk((v & m) != 0, "UC_FAIL", $sformatf("GPIO pin %0d rise status not set, read 0x%08h", q, v));
      wrc(GB + 32'h580, 32'hFFFF_FFFF);  #1us;
      rdc(GB + 32'h600, v);  bchk((v & m) == 0, "UC_FAIL", $sformatf("GPIO pin %0d rise status not cleared, read 0x%08h", q, v));
      wrc(GB + 32'h380, 32'h0);
      wrc(GB + 32'h400, m);
      pin_vif.gpio_in[q] = 1'b0;  #1us;
      rdc(GB + 32'h680, v);  bchk((v & m) != 0, "UC_FAIL", $sformatf("GPIO pin %0d fall status not set, read 0x%08h", q, v));
      wrc(GB + 32'h580, 32'hFFFF_FFFF);  #1us;
      wrc(GB + 32'h400, 32'h0);
    end
    for (int q = 1; q < 32; q++) begin
      m = 32'h1 << q;
      if (q < 16) wrc(GB + 32'h008, 32'h1 << (2*q));
      else        wrc(GB + 32'h00C, 32'h1 << (2*(q-16)));
      wrc(GB + 32'h180, m);  #1us;
      bchk(pin_vif.gpio_out[q] === 1'b1, "UC_FAIL", $sformatf("GPIO pad %0d not driven high", q));
      wrc(GB + 32'h180, 32'h0);  #1us;
      bchk(pin_vif.gpio_out[q] === 1'b0, "UC_FAIL", $sformatf("GPIO pad %0d not driven low", q));
    end
    wrc(GB + 32'h008, 32'h0);  wrc(GB + 32'h00C, 32'h0);
    wrc(GB + 32'h080, 32'h0);  wrc(GB + 32'h004, 32'h0);
  endtask

  // extra 2: fill the UART RX FIFO (16 characters in loopback), then read them back in order
  task uc_uart_full();
    bit [31:0] v, lsr;
    uart_setup(8'h03, 8'h10);
    rdc(UB + 32'h14, lsr);
    if (lsr[0]) begin
      rdc(UB + 32'h00, v);
      `uvm_warning("UC_NOTE", $sformatf("stray character 0x%02h in RX FIFO after setup, LSR=0x%02h", v[7:0], lsr[7:0]))
      for (int n = 0; n < 20 && lsr[0]; n++) begin rdc(UB + 32'h00, v); rdc(UB + 32'h14, lsr); end
    end
    rdc(UB + 32'h14, lsr);
    if (lsr[0]) begin
      rdc(UB + 32'h00, v);
      `uvm_warning("UC_NOTE", $sformatf("stray character 0x%02h in RX FIFO after setup, LSR=0x%02h", v[7:0], lsr[7:0]))
      for (int n = 0; n < 20 && lsr[0]; n++) begin rdc(UB + 32'h00, v); rdc(UB + 32'h14, lsr); end
    end
    for (int c = 0; c < 16; c++) wrc(UB + 32'h00, 32'h30 + c);
    for (int n = 0; n < 2500; n++) rdc(UB + 32'h14, lsr);
    bchk(lsr[0] == 1, "UC_FAIL", $sformatf("UART full: no data ready, LSR=0x%02h", lsr[7:0]));
    for (int c = 0; c < 16; c++) begin
      rdc(UB + 32'h00, v);
      bchk(v[7:0] == 8'h30 + 8'(c), "UC_FAIL", $sformatf("UART full: char %0d expected 0x%02h got 0x%02h", c, 8'h30 + 8'(c), v[7:0]));
    end
    rdc(UB + 32'h14, lsr);
    bchk(lsr[0] == 0, "UC_FAIL", $sformatf("UART full: data still pending after 16 reads, LSR=0x%02h", lsr[7:0]));
    wrc(UB + 32'h10, 0);  wrc(UB + 32'h0C, 0);  wrc(UB + 32'h08, 0);
  endtask

  // extra 3: the 6.8 traffic again, with timer sources 6..9 enabled in the PLIC
  task uc_stress_irq();
    get_vifs();
    for (int s = 6; s < 10; s++) wrc(32'h3000_5000 + 32'h08 + 4*s, 32'h1);
    wrc(32'h3000_5000 + 32'h30, 32'h3C0);
    wrc(32'h3000_5000 + 32'h34, 32'h0);
    uc_stress();
    `uvm_info("UC_IRQ", $sformatf("after stress with PLIC on: seen_rise=%b seen_irq=%b", irq_vif.seen_rise, irq_vif.seen_irq), UVM_LOW)
    wrc(32'h3000_5000 + 32'h30, 32'h0);
    for (int s = 6; s < 10; s++) wrc(32'h3000_5000 + 32'h08 + 4*s, 32'h0);
  endtask

  // extra 4 (+ALIGN_PROBE): log-only unaligned accesses
  task uc_align_probe();
    bit [31:0] a, v;
    bit [1:0]  rr, rw;
    bit [31:0] addrs[3] = '{32'h3000_2009, 32'h3000_200A, 32'h3000_200B};
    foreach (addrs[i]) begin
      a = addrs[i];
      wr32(a, 32'h1234_5678, 4'hF, rw);
      rd32(a, v, rr);
      `uvm_info("UC_ALIGN", $sformatf("unaligned 0x%08h: write resp=%0d, read resp=%0d data=0x%08h", a, rw, rr, v), UVM_LOW)
    end
    wr32(32'h3000_2008, 32'h0, 4'hF, rw);
  endtask


  virtual task body();
    uc_uart_loopback();
    uc_uart_irq();
    uc_uart_probe();
    uc_timer();
    uc_gpio();
    uc_gpio_pins();
    uc_i2c_probe();
    uc_spi_probe();
    uc_stress();
    uc_gap();
    uc_strobes();
    if ($test$plusargs("EXTRA")) begin
      uc_gpio_allpins();
      uc_uart_full();
      uc_stress_irq();
    end
    if ($test$plusargs("ALIGN_PROBE")) uc_align_probe();
    uc_clint();
    uc_clint_irq();
    `uvm_info("UC_SUM", $sformatf("use cases done: checks pass=%0d fail=%0d", n_pass, n_fail), UVM_LOW)
  endtask
endclass : SubsystemUseCaseSeq

`endif
