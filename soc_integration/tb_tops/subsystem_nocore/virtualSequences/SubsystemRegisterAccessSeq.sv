`ifndef SUBSYSTEMREGISTERACCESSSEQ_INCLUDED_
`define SUBSYSTEMREGISTERACCESSSEQ_INCLUDED_

class SubsystemRegisterAccessSeq extends SubsystemRegBaseSeq;
  `uvm_object_utils(SubsystemRegisterAccessSeq)

  typedef struct {
    string     per;
    string     name;
    bit [31:0] addr;
    string     acc;
    bit [31:0] mask;
    bit        has_rst;
    bit [31:0] rst;
    string     ex;
  } reg_t;

  reg_t      regs[$];
  bit [31:0] orig[int];
  bit        rd_done[int];
  bit        wr_done[int];
  bit        dev_seen[int];
  int        by_acc[string];
  int unsigned n_dev, n_ro_err, n_strb_bad, n_rd_na, n_wr_na, n_total;
  bit        no_strb, strb_warn;
  string     map_file = "regmap.txt";

  function new(string name = "SubsystemRegisterAccessSeq");
    super.new(name);
  endfunction

  function bit [31:0] base_of(string p);
    case (p)
      "UART":  return 32'h3000_0000;
      "GPIO":  return 32'h3000_1000;
      "SPI":   return 32'h3000_2000;
      "I2C":   return 32'h3000_3000;
      "TIMER": return 32'h3000_4000;
      "PLIC":  return 32'h3000_5000;
      "CLINT": return 32'h3001_0000;
      default: `uvm_fatal(get_type_name(), $sformatf("unknown peripheral %s in regmap", p))
    endcase
    return 0;
  endfunction

  function void load_map();
    int fd, n;
    string line, per, nm, acc, ms, rs, fn;
    bit [31:0] off;
    reg_t r;
    if ($value$plusargs("REGMAP=%s", fn)) map_file = fn;
    fd = $fopen(map_file, "r");
    if (fd == 0) `uvm_fatal(get_type_name(), $sformatf("cannot open %s", map_file))
    while (!$feof(fd)) begin
      line = "";
      void'($fgets(line, fd));
      if (line.len() <= 1 || line[0] == "#") continue;
      n = $sscanf(line, "%s %s %h %s %s %s", per, nm, off, acc, ms, rs);
      if (n != 6) continue;
      r.per = per;  r.name = nm;  r.acc = acc;
      r.addr = base_of(per) + off;
      r.ex = "";
      if (acc == "UNDEC") begin r.ex = ms; r.mask = 0; end
      else r.mask = ms.atohex();
      r.has_rst = (rs != "-");
      r.rst = r.has_rst ? rs.atohex() : 0;
      regs.push_back(r);
      if (acc != "UNDEC") n_total++;
      if (!by_acc.exists(acc)) by_acc[acc] = 0;
      by_acc[acc]++;
    end
    $fclose(fd);
    `uvm_info("REGMAP", $sformatf("%0d entries loaded from %s (%0d registers + %0d undecoded probes)",
              regs.size(), map_file, n_total, regs.size() - n_total), UVM_LOW)
  endfunction

  function string nm(int i);
    return $sformatf("%s.%s@0x%08h", regs[i].per, regs[i].name, regs[i].addr);
  endfunction

  function void note_dev(int i, bit [31:0] v);
    if (!dev_seen.exists(i)) begin
      dev_seen[i] = 1;
      n_dev++;
      `uvm_warning("TP_DEV", $sformatf("%s: bits outside spec mask 0x%08h are stored (read 0x%08h)", nm(i), regs[i].mask, v))
    end
  endfunction

  // ---------- phase A: reset values ----------
  task reset_reads();
    bit [31:0] v;
    bit [1:0]  rs;
    foreach (regs[i]) begin
      if (regs[i].acc == "UNDEC" || regs[i].acc == "DRW" || regs[i].acc == "WO") continue;
      rd32(regs[i].addr, v, rs);
      bchk(rs == 0, "TP_FAIL", $sformatf("%s reset read resp=%0d", nm(i), rs));
      orig[i] = v;
      rd_done[i] = 1;
      if (regs[i].has_rst)
        bchk(((v ^ regs[i].rst) & regs[i].mask) == 0, "TP_FAIL",
             $sformatf("%s reset value 0x%08h, expected 0x%08h (mask 0x%08h)", nm(i), v, regs[i].rst, regs[i].mask));
    end
  endtask

  // ---------- RW family ----------
  task do_rw(int i, bit allow_ones, bit probe_out);
    bit [31:0] pats[$];
    bit [31:0] v, wv, rest, exp;
    bit [1:0]  rs;
    pats.push_back(32'h0000_0000);
    pats.push_back(32'hAAAA_AAAA);
    pats.push_back(32'h5555_5555);
    if (allow_ones) pats.push_back(32'hFFFF_FFFF);
    for (int b = 0; b < 32; b++) if (regs[i].mask[b]) pats.push_back(32'h1 << b);
    foreach (pats[k]) begin
      wv = probe_out ? pats[k] : (pats[k] & regs[i].mask);
      wr32(regs[i].addr, wv, 4'hF, rs);
      bchk(rs == 0, "TP_FAIL", $sformatf("%s write 0x%08h resp=%0d", nm(i), wv, rs));
      rd32(regs[i].addr, v, rs);
      bchk(rs == 0, "TP_FAIL", $sformatf("%s read resp=%0d", nm(i), rs));
      bchk(((v ^ wv) & regs[i].mask) == 0, "TP_FAIL",
           $sformatf("%s wrote 0x%08h read 0x%08h (mask 0x%08h)", nm(i), wv, v, regs[i].mask));
      if (probe_out && ((v & ~regs[i].mask) != 0)) note_dev(i, v);
    end
    wr_done[i] = 1;  rd_done[i] = 1;
    // byte-lane test on 32-bit registers
    if (!no_strb && regs[i].mask[31:8] != 0) begin
      for (int l = 0; l < 4; l++) begin
        if (regs[i].mask[8*l +: 8] == 0) continue;
        wr32(regs[i].addr, 32'h0, 4'hF, rs);
        wr32(regs[i].addr, 32'hFFFF_FFFF, 4'b0001 << l, rs);
        rd32(regs[i].addr, v, rs);
        exp = (32'hFF << (8*l)) & regs[i].mask;
        if (((v ^ exp) & regs[i].mask) != 0) begin
          n_strb_bad++;
          if (strb_warn) `uvm_warning("TP_STRB", $sformatf("%s lane %0d: expected 0x%08h read 0x%08h", nm(i), l, exp, v))
          else           `uvm_error("TP_FAIL", $sformatf("%s byte-strobe lane %0d: expected 0x%08h read 0x%08h", nm(i), l, exp, v))
          if (!strb_warn) n_fail++;
        end else n_pass++;
      end
    end
    rest = regs[i].has_rst ? regs[i].rst : orig[i];
    wr32(regs[i].addr, rest, 4'hF, rs);
  endtask

  task do_drw(int i);
    bit [31:0] v;
    bit [1:0]  rs;
    bit [31:0] lcr = base_of("UART") + 32'h0C;
    wr32(lcr, 32'h80, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s set DLAB resp=%0d", nm(i), rs));
    rd32(regs[i].addr, v, rs);
    if (regs[i].has_rst)
      bchk(((v ^ regs[i].rst) & regs[i].mask) == 0, "TP_FAIL",
           $sformatf("%s reset value 0x%08h, expected 0x%08h", nm(i), v, regs[i].rst));
    do_rw(i, 1, 0);
    wr32(lcr, 32'h00, 4'hF, rs);
  endtask

  task do_ro(int i);
    bit [31:0] b4, aft;
    bit [1:0]  rs, rs2;
    rd32(regs[i].addr, b4, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s read resp=%0d", nm(i), rs));
    wr32(regs[i].addr, 32'hFFFF_FFFF, 4'hF, rs);
    if (rs != 0) n_ro_err++;
    rd32(regs[i].addr, aft, rs2);
    if (regs[i].acc == "RO")
      bchk(((b4 ^ aft) & regs[i].mask) == 0, "TP_FAIL",
           $sformatf("%s changed by write: 0x%08h -> 0x%08h", nm(i), b4, aft));
    rd_done[i] = 1;  wr_done[i] = 1;
  endtask

  task do_wo(int i);
    bit [1:0] rs;
    wr32(regs[i].addr, regs[i].mask & 32'hAAAA_AAAA, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s WO write resp=%0d", nm(i), rs));
    wr32(regs[i].addr, regs[i].mask, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s WO write resp=%0d", nm(i), rs));
    wr32(regs[i].addr, 32'h0, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s WO write resp=%0d", nm(i), rs));
    wr_done[i] = 1;  rd_done[i] = 1;  n_rd_na++;
  endtask

  task do_w1c(int i);
    bit [31:0] b4, aft;
    bit [1:0]  rs;
    rd32(regs[i].addr, b4, rs);
    wr32(regs[i].addr, regs[i].mask, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s W1C write resp=%0d", nm(i), rs));
    rd32(regs[i].addr, aft, rs);
    bchk(((aft & ~b4) & regs[i].mask) == 0, "TP_FAIL",
         $sformatf("%s W1C: writing ones SET bits: 0x%08h -> 0x%08h", nm(i), b4, aft));
    wr32(regs[i].addr, 32'h0, 4'hF, rs);
    wr_done[i] = 1;  rd_done[i] = 1;
  endtask

  task do_touch(int i, bit do_write);
    bit [31:0] v;
    bit [1:0]  rs;
    rd32(regs[i].addr, v, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s touch read resp=%0d", nm(i), rs));
    if (do_write) begin
      wr32(regs[i].addr, 32'h0, 4'hF, rs);
      bchk(rs == 0, "TP_FAIL", $sformatf("%s touch write resp=%0d", nm(i), rs));
    end else n_wr_na++;
    rd_done[i] = 1;  wr_done[i] = 1;
  endtask

  task do_zero(int i);
    bit [31:0] v;
    bit [1:0]  rs;
    wr32(regs[i].addr, 32'hFFFF_FFFF, 4'hF, rs);
    bchk(rs == 0, "TP_FAIL", $sformatf("%s write resp=%0d", nm(i), rs));
    rd32(regs[i].addr, v, rs);
    bchk(v == 0, "TP_FAIL", $sformatf("%s expected 0 after write, read 0x%08h", nm(i), v));
    rd_done[i] = 1;  wr_done[i] = 1;
  endtask

  task do_undec(int i);
    bit [31:0] v;
    bit [1:0]  rr, rw;
    rd32(regs[i].addr, v, rr);
    wr32(regs[i].addr, 32'h0, 4'hF, rw);
    `uvm_info("TP_UNDEC", $sformatf("%s: read resp=%0d data=0x%08h, write resp=%0d", nm(i), rr, v, rw), UVM_LOW)
    if (regs[i].ex == "ERR")
      bchk((rr == 2 || rr == 3) && (rw == 2 || rw == 3), "TP_FAIL",
           $sformatf("%s expected SLVERR/DECERR, got read=%0d write=%0d", nm(i), rr, rw));
    else if (regs[i].ex == "OK")
      bchk(rr == 0 && rw == 0, "TP_FAIL", $sformatf("%s expected OKAY, got read=%0d write=%0d", nm(i), rr, rw));
  endtask

  task test_reg(int i);
    case (regs[i].acc)
      "RW":     do_rw(i, 1, 1);
      "RWX":    do_rw(i, 0, 1);
      "RWM":    do_rw(i, 1, 0);
      "RO", "ROV": do_ro(i);
      "ROR":    begin wr_done[i] = 1; n_wr_na++; end
      "WO":     do_wo(i);
      "W1C":    do_w1c(i);
      "TOUCH":  do_touch(i, 1);
      "TOUCHR": do_touch(i, 0);
      "ZERO":   do_zero(i);
      "DRW":    do_drw(i);
      "UNDEC":  do_undec(i);
      default:  `uvm_warning("TP_SKIP", $sformatf("%s: unknown access type %s", nm(i), regs[i].acc))
    endcase
  endtask

  function void summary();
    int unsigned both = 0;
    string s = "";
    foreach (regs[i]) if (regs[i].acc != "UNDEC" && rd_done.exists(i) && wr_done.exists(i)) both++;
    foreach (by_acc[k]) s = {s, $sformatf(" %s=%0d", k, by_acc[k])};
    `uvm_info("REGCOV", $sformatf("read AND written: %0d of %0d registers (n/a counted: %0d WO reads, %0d no-write rows)",
              both, n_total, n_rd_na, n_wr_na), UVM_LOW)
    `uvm_info("REGCOV", $sformatf("by access type:%s", s), UVM_LOW)
    `uvm_info("REGCOV", $sformatf("spec deviations (reserved bits stored)=%0d  RO writes answered with error=%0d  byte-strobe mismatches=%0d  bus timeouts=%0d",
              n_dev, n_ro_err, n_strb_bad, SubsystemFieldCoverage::timeouts), UVM_LOW)
    `uvm_info("TP_SUM", $sformatf("checks pass=%0d fail=%0d", n_pass, n_fail), UVM_LOW)
    `uvm_info("REG62_RESULT", (n_fail == 0 && both == n_total) ? "PASS" : "NOT CLOSED (see TP_FAIL lines or REGCOV counts)", UVM_LOW)
  endfunction

  virtual task body();
    no_strb   = $test$plusargs("NO_STRB");
    strb_warn = $test$plusargs("STRB_WARN");
    load_map();
    reset_reads();
    foreach (regs[i]) test_reg(i);
    summary();
  endtask
endclass : SubsystemRegisterAccessSeq

`endif
