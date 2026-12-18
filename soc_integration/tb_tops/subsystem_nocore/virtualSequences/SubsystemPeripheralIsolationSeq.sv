`ifndef SUBSYSTEMPERIPHERALISOLATIONSEQ_INCLUDED_
`define SUBSYSTEMPERIPHERALISOLATIONSEQ_INCLUDED_

// =============================================================================
// SubsystemPeripheralIsolationSeq  -  P1, test plan section 6.5 (+ 6.2.6, 6.8.10)
//   6.5.4 .. 6.5.10  each peripheral: register write/readback through the integrated subsystem
//   6.5.11 / 6.2.6   isolation: write one peripheral, every other peripheral keeps its value
//   6.5.12 / 6.5.1x  peripheral switching: round-robin reads, every read returns the right peripheral's value
//   6.5.14           state preservation after many accesses to other peripherals
//   6.8.10           isolation under traffic: read one peripheral while another is being written (read and write channels in parallel)
//   (6.5.13 response isolation and 6.3.x routing are checked by MemMapDecodeChecker on every transaction.)
//
// One safe read/write register per peripheral. UART SCR, GPIO PADOUT, SPI CLKDIV, PLIC PRIO1 (bit 0), CLINT MTIMECMP low
// are ASSUMED from the earlier register tables: confirm them from the RTL. I2C and TIMER have no register yet:
// they are SKIPPED (loudly) until you pass  +ISO_I2C_ADDR=<hex> +ISO_I2C_MASK=<hex>  and the TIMER equivalents.
// =============================================================================
class SubsystemPeripheralIsolationSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemPeripheralIsolationSeq)

  typedef struct {
    string     name;
    string     tid;        // test-plan id of the integration check for this peripheral
    bit [31:0] addr;
    bit [31:0] mask;       // implemented read/write bits
    bit        valid;
  } iso_reg_t;

  iso_reg_t    regs[$];
  bit [31:0]   shadow[string];
  int unsigned n_random = 200;

  function new(string name = "SubsystemPeripheralIsolationSeq");
    super.new(name);
  endfunction : new

  function void add(string n, string t, bit [31:0] a, bit [31:0] m, bit v);
    iso_reg_t r;
    r.name = n;  r.tid = t;  r.addr = a;  r.mask = m;  r.valid = v;
    regs.push_back(r);
  endfunction : add

  function void build_regs();
    bit [31:0] a, m;
    import subsystem_addr_map_pkg::*;
    add("UART_LCR",     "6.5.4",  UART_R.lo + 32'h0C,   32'h0000_007F, 1);                 //ADAPT confirm from obi_uart RTL
    add("GPIO_OUT",  "6.5.5",  GPIO_R.lo + 32'h180,   32'hFFFF_FFFF, 1);
    add("SPI_CLKDIV",   "6.5.6",  SPI_R.lo  + 32'h04,   32'h0000_00FF, 1);                 //ADAPT mask
    if ($value$plusargs("ISO_I2C_ADDR=%h", a) && $value$plusargs("ISO_I2C_MASK=%h", m))
      add("I2C_REG",    "6.5.7",  a, m, 1);
    else add("I2C_REG", "6.5.7", I2C_R.lo, 32'h0, 0);
    if ($value$plusargs("ISO_TIMER_ADDR=%h", a) && $value$plusargs("ISO_TIMER_MASK=%h", m))
      add("TIMER_REG",  "6.5.8",  a, m, 1);
    else add("TIMER_REG", "6.5.8", TIMER_R.lo, 32'h0, 0);
    add("PLIC_PRIO1",   "6.5.9",  PLIC_R.lo + 32'h00C,  32'h0000_0001, 1);                 // bit 0 only: independent of the priority width
    add("CLINT_MTCMPL", "6.5.10", CLINT_R.lo + 32'h4000, 32'hFFFF_FFFF, 1);                //ADAPT confirm CLINT layout
  endfunction : build_regs

  function bit [31:0] pattern(int unsigned i, int unsigned k, bit [31:0] mask);
    bit [31:0] p;
    p = (32'hA5A5_0000 ^ (i * 32'h0101_0101) ^ (k * 32'h0000_3C5A)) | (k + 1);
    return p & mask;
  endfunction : pattern

  task body();
    bit [31:0] d, exp, p;
    bit        bad, writer_done;
    int unsigned a_idx, b_idx;
    int unsigned idxq[$];

    init_common();
    check_capture();
    if (!cap_ok) begin result("6.5.x", 1'b0, "read-data capture not verified: no isolation result can be trusted"); summary(); return; end
    build_regs();

    // ---------------------------------------------------------------- 6.5.4 - 6.5.10 : write / readback per peripheral
    foreach (regs[i]) begin
      if (!regs[i].valid) begin skip(regs[i].tid, $sformatf("%s: no read/write register configured (+ISO_..._ADDR/_MASK)", regs[i].name)); continue; end
      idxq.push_back(i);
      p = pattern(i, 0, regs[i].mask);
      wr32(regs[i].addr, p);
      rd32(regs[i].addr, d);
      shadow[regs[i].name] = p;
      result(regs[i].tid, (d & regs[i].mask) === p, $sformatf("%s write 0x%08h readback 0x%08h", regs[i].name, p, d & regs[i].mask));
    end
    if (idxq.size() < 2) begin
      result("6.5.11", 1'b0, "fewer than 2 usable peripherals: isolation NOT demonstrated");
      summary();  return;
    end

    // ---------------------------------------------------------------- 6.5.11 / 6.2.6 : write one, all others unchanged
    foreach (idxq[w]) begin
      bad = 0;
      for (int k = 1; k <= 4; k++) begin
        p = pattern(idxq[w], k, regs[idxq[w]].mask);
        wr32(regs[idxq[w]].addr, p);
        shadow[regs[idxq[w]].name] = p;
        rd32(regs[idxq[w]].addr, d);
        if ((d & regs[idxq[w]].mask) !== p) bad = 1;
        foreach (idxq[o]) if (o != w) begin
          rd32(regs[idxq[o]].addr, d);
          if ((d & regs[idxq[o]].mask) !== (shadow[regs[idxq[o]].name] & regs[idxq[o]].mask)) begin
            bad = 1;
            `uvm_info("TP_DETAIL", $sformatf("write %s changed %s: read 0x%08h expect 0x%08h", regs[idxq[w]].name, regs[idxq[o]].name,
                      d & regs[idxq[o]].mask, shadow[regs[idxq[o]].name] & regs[idxq[o]].mask), UVM_NONE)
          end
        end
      end
      result("6.5.11", !bad, $sformatf("writes to %s (4 patterns): it reads back, all other peripherals unchanged", regs[idxq[w]].name));
      result("6.2.6",  !bad, $sformatf("register access isolation after writes to %s", regs[idxq[w]].name));
    end

    // ---------------------------------------------------------------- 6.5.12 : peripheral switching, round-robin reads
    bad = 0;
    for (int r = 0; r < 20; r++)
      foreach (idxq[k]) begin
        rd32(regs[idxq[k]].addr, d);
        if ((d & regs[idxq[k]].mask) !== (shadow[regs[idxq[k]].name] & regs[idxq[k]].mask)) bad = 1;
      end
    result("6.5.12", !bad, "20 round-robin read passes over all peripherals: each read returns its own peripheral's value");

    // ---------------------------------------------------------------- 6.5.14 : state preservation after random accesses
    for (int n = 0; n < n_random; n++) begin
      int unsigned t;
      t = idxq[$urandom_range(idxq.size() - 1)];
      if ($urandom_range(1)) begin
        p = pattern(t, $urandom_range(7, 5), regs[t].mask) ^ ($urandom() & regs[t].mask);
        p = p & regs[t].mask;
        wr32(regs[t].addr, p);
        shadow[regs[t].name] = p;
      end else begin
        rd32(regs[t].addr, d);
      end
    end
    foreach (idxq[k]) begin
      rd32(regs[idxq[k]].addr, d);
      result("6.5.14", (d & regs[idxq[k]].mask) === (shadow[regs[idxq[k]].name] & regs[idxq[k]].mask),
             $sformatf("%s keeps its state after %0d random accesses across peripherals", regs[idxq[k]].name, n_random));
    end

    // ---------------------------------------------------------------- 6.8.10 : isolation under traffic (read channel vs write channel in parallel)
    a_idx = idxq[0];  b_idx = idxq[1];
    rd32(regs[a_idx].addr, d);
    exp = d & regs[a_idx].mask;
    bad = 0;  writer_done = 0;
    fork
      begin : writer                                   // keep writing peripheral B
        for (int n = 0; n < 60; n++) begin
          bit [31:0] q;
          q = pattern(b_idx, n + 10, regs[b_idx].mask);
          wr32(regs[b_idx].addr, q);
          shadow[regs[b_idx].name] = q;
        end
        writer_done = 1;
      end
      begin : reader                                   // meanwhile read peripheral A, which must not change
        bit [31:0] rv;
        while (!writer_done) begin
          rd32(regs[a_idx].addr, rv);
          if ((rv & regs[a_idx].mask) !== exp) bad = 1;
        end
      end
    join
    rd32(regs[b_idx].addr, d);
    `uvm_info("TP_DBG", $sformatf("6.8.10 bad=%0b  B_got=0x%08h  B_exp=0x%08h  A_exp=0x%08h", bad, d, shadow[regs[b_idx].name], exp), UVM_NONE)
    result("6.8.10", !bad && ((d & regs[b_idx].mask) === (shadow[regs[b_idx].name] & regs[b_idx].mask)),
           $sformatf("%s read repeatedly while %s was written: no interference, %s holds its last value", regs[a_idx].name, regs[b_idx].name, regs[b_idx].name));

    summary();
  endtask : body

endclass : SubsystemPeripheralIsolationSeq

`endif

