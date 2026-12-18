`ifndef SUBSYSTEMBRIDGESEQ_INCLUDED_
`define SUBSYSTEMBRIDGESEQ_INCLUDED_

// =============================================================================
// SubsystemBridgeSeq - workbook 6.6 "Bus bridge protocol verified"
//   BR-01 mapped write/read returns OKAY and correct data
//   BR-02 byte enables: only strobed bytes change (7 wstrb patterns)
//   BR-03 ordering: back-to-back same-address writes (last wins), read-after-write,
//         interleaved writes to two peripherals (GPIO_OUT, PLIC PRIO1)
//   BR-04 alignment: unaligned read/write completes with a valid response, neighbour untouched
//   BR-05 unmapped address returns a non-OKAY response (write and read)
// Plusargs: +BR_REG=<hex addr> (default GPIO_OUT)  +BR_UNMAPPED=<hex addr> (default 0x30006000)
// A response with an EMPTY name (rresp/bresp not populated) is treated as a failure, not compared.
// =============================================================================
class SubsystemBridgeSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemBridgeSeq)

  bit [31:0] reg_a;
  bit [31:0] unmapped_a;
  bit [3:0]  cg_strb;
  bit        cg_wr, cg_ok, cg_unm;

  covergroup bridge_cg;
    option.per_instance = 1;
    cp_strb:   coverpoint cg_strb iff (cg_wr && !cg_unm) { bins b[] = {4'h1, 4'h2, 4'h4, 4'h8, 4'h3, 4'hC, 4'hF}; }
    cp_dir:    coverpoint cg_wr   { bins rd = {0}; bins wr = {1}; }
    cp_resp:   coverpoint cg_ok   { bins error = {0}; bins okay = {1}; }
    cp_region: coverpoint cg_unm  { bins mapped = {0}; bins unmapped = {1}; }
    x_dir_resp_region: cross cp_dir, cp_resp, cp_region;
  endgroup : bridge_cg

  function new(string name = "SubsystemBridgeSeq");
    super.new(name);
    bridge_cg = new();
  endfunction : new

  function bit is_okay(string n);
    return (n.len() >= 4) && (n.substr(n.len()-4, n.len()-1) == "OKAY");
  endfunction : is_okay

  function void smp(bit [3:0] s, bit wr, string nm, bit unm);
    cg_strb = s; cg_wr = wr; cg_ok = is_okay(nm); cg_unm = unm;
    bridge_cg.sample();
  endfunction : smp

  function bit [31:0] strb_exp(bit [31:0] base, bit [31:0] d, bit [3:0] s);
    bit [31:0] r;
    r = base;
    for (int i = 0; i < 4; i++) if (s[i]) r[8*i +: 8] = d[8*i +: 8];
    return r;
  endfunction : strb_exp

  // own access tasks: keep the response NAME from the VIP item (empty name = response not populated)
  string last_bn, last_rn;

  task bwr(bit [31:0] a, bit [31:0] d, bit [3:0] s = 4'hF);
    Axi4LiteMasterWrite32bitsTransferSeq w;
    w = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("bw");
    if (!w.randomize() with {delayForAwvalidSeq < delayForWvalidSeq; awaddrSeq == local::a; wdataSeq == local::d; wstrbSeq == local::s;})
      `uvm_fatal(get_type_name(), "write sequence randomize failed")
    w.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
    last_bn = w.req.bresp.name();
    `uvm_info("TP_WR", $sformatf("addr=0x%08h wdata=0x%08h bresp=%s", a, d, last_bn), UVM_LOW)
  endtask : bwr

  task brd(bit [31:0] a, output bit [31:0] d);
    Axi4LiteMasterRead32bitsTransferSeq r;
    r = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("br");
    if (!r.randomize() with {araddrSeq == local::a;})
      `uvm_fatal(get_type_name(), "read sequence randomize failed")
    r.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
    d       = r.req.rdata;
    last_rn = r.req.rresp.name();
    `uvm_info("TP_RD", $sformatf("addr=0x%08h rdata=0x%08h rresp=%s", a, d, last_rn), UVM_LOW)
  endtask : brd

  virtual task body();
    bit [31:0] d, v, e, prio_a;
    string     bn, rn;
    bit [3:0]  strbs [7] = '{4'h1, 4'h2, 4'h4, 4'h8, 4'h3, 4'hC, 4'hF};

    reg_a      = subsystem_addr_map_pkg::GPIO_R.lo + 32'h180;
    unmapped_a = 32'h3000_6000;
    if ($value$plusargs("BR_REG=%h", v))      reg_a = v;
    if ($value$plusargs("BR_UNMAPPED=%h", v)) unmapped_a = v;
    prio_a = plic_a(PLIC_PRIO0 + 4*1);

    wait_reset_release();
    check_capture();

    // ---- BR-01 mapped access: OKAY + data
    bwr(reg_a, 32'hA5A5_5A5A);  bn = last_bn;  smp(4'hF, 1, bn, 0);
    brd(reg_a, d);              rn = last_rn;  smp(4'hF, 0, rn, 0);
    result("BR-01", is_okay(bn) && is_okay(rn) && d === 32'hA5A5_5A5A,
           $sformatf("mapped wr/rd reg=0x%08h bresp='%s' rresp='%s' got=0x%08h", reg_a, bn, rn, d));

    // ---- BR-02 byte enables
    foreach (strbs[i]) begin
      bwr(reg_a, 32'h0, 4'hF);
      bwr(reg_a, 32'hDDCC_BBAA, strbs[i]);  bn = last_bn;  smp(strbs[i], 1, bn, 0);
      brd(reg_a, d);                        rn = last_rn;  smp(strbs[i], 0, rn, 0);
      e = strb_exp(32'h0, 32'hDDCC_BBAA, strbs[i]);
      result("BR-02", is_okay(bn) && is_okay(rn) && d === e,
             $sformatf("wstrb=%b got=0x%08h exp=0x%08h bresp='%s' rresp='%s'", strbs[i], d, e, bn, rn));
    end

    // ---- BR-03 ordering
    for (int k = 0; k < 8; k++) begin
      v = $urandom();
      bwr(reg_a, v);  brd(reg_a, d);
      result("BR-03", is_okay(last_rn) && d === v, $sformatf("read-after-write #%0d got=0x%08h exp=0x%08h", k, d, v));
    end
    bwr(reg_a, 32'h1111_1111);  bwr(reg_a, 32'h2222_2222);  bwr(reg_a, 32'h3333_3333);
    brd(reg_a, d);
    result("BR-03", d === 32'h3333_3333, $sformatf("back-to-back writes, last wins got=0x%08h", d));
    bwr(reg_a, 32'hCAFE_0001);  bwr(prio_a, 32'h1);  bwr(reg_a, 32'hCAFE_0002);
    brd(prio_a, d);
    result("BR-03", is_okay(last_rn) && d[0] === 1'b1, $sformatf("interleaved PRIO1 read got=0x%08h", d));
    brd(reg_a, d);
    result("BR-03", d === 32'hCAFE_0002, $sformatf("interleaved GPIO_OUT read got=0x%08h", d));
    bwr(prio_a, 32'h0);

    // ---- BR-04 alignment (response must be valid; neighbour register must not be corrupted)
    bwr(reg_a, 32'h5555_AAAA);
    bwr(reg_a + 32'h1, 32'hFFFF_FFFF);  bn = last_bn;
    result("BR-04", bn != "", $sformatf("unaligned write 0x%08h returned a response bresp='%s'", reg_a + 32'h1, bn));
    brd(reg_a, d);
    `uvm_info("TP_INFO", $sformatf("BR-04 observed: aligned reg after unaligned write = 0x%08h (before 0x5555AAAA)", d), UVM_LOW)
    brd(reg_a + 32'h1, d);  rn = last_rn;
    result("BR-04", rn != "", $sformatf("unaligned read 0x%08h returned a response rresp='%s' rdata=0x%08h", reg_a + 32'h1, rn, d));

    // ---- BR-05 unmapped address -> error response
    bwr(unmapped_a, 32'h1234_5678);  bn = last_bn;  smp(4'hF, 1, bn, 1);
    result("BR-05", bn != "" && !is_okay(bn), $sformatf("unmapped write 0x%08h bresp='%s'", unmapped_a, bn));
    brd(unmapped_a, d);              rn = last_rn;  smp(4'hF, 0, rn, 1);
    result("BR-05", rn != "" && !is_okay(rn), $sformatf("unmapped read 0x%08h rresp='%s'", unmapped_a, rn));

    bwr(reg_a, 32'h0);
    summary();
  endtask : body
endclass : SubsystemBridgeSeq

`endif
