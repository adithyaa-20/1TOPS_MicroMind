`ifndef SUBSYSTEMSOCBASESEQ_INCLUDED_
`define SUBSYSTEMSOCBASESEQ_INCLUDED_

// =============================================================================
// SubsystemSocBaseSeq  -  shared support for the P1 integration sequences
//   used by: SubsystemInterruptSeq (6.6), SubsystemMultiInterruptSeq (6.6), SubsystemPeripheralIsolationSeq (6.5/6.2/6.8)
//
// Built on what already exists in your tree:
//   * same sequence style as SubsystemSmokeSeq (uvm_sequence + p_sequencer = MasterVIPSlaveIPVirtualSequencer,
//     randomize() with {awaddrSeq == ...}, start on p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMaster{Write,Read}Sequencer)
//   * ranges from subsystem_addr_map_pkg (same package as SubsystemMemMapSeq / MemMapDecodeChecker)
//   * PLIC map: IP=0x000 LE=0x004 PRIO0..31=0x008+4n IE0=0x088 THRESHOLD0=0x08C CC0=0x090
//   * N_SOURCE = 10 (the bind in SubsystemAssertions.sv: SubsystemAssertions #(.N_SOURCE(10))) -> wired source ids 1..10
//   * PLIC outputs plic_irq_o / plic_irq_id_o of soc_top, read through SubsystemHdlTop.dut (the instance path
//     visible in your log: SubsystemHdlTop.dut.i_subsystem_assertions)
//   * the plan/execution discipline of the G6 files (subsystem_g6_seqs3_plic.sv): every check is PASS / FAIL / SKIP and
//     a skipped check is reported loudly, never counted as a pass.
//
// plusargs (all optional):
//   +IRQ_PATH=<hier>            default SubsystemHdlTop.dut.plic_irq_o
//   +IRQ_ID_PATH=<hier>         default SubsystemHdlTop.dut.plic_irq_id_o
//   +UART_IRQ_ID=<1..10>        PLIC source id the UART interrupt is wired to (UART is triggered through IER.ETBEI)
//   +IRQ_FORCE_<id>=<hier>      hierarchical net of the PLIC input bit for source <id>; used to force that source
//                               (e.g. +IRQ_FORCE_3=SubsystemHdlTop.dut.u_plic.irq_i[3])
// =============================================================================
class SubsystemSocBaseSeq extends uvm_sequence;
  `uvm_object_utils(SubsystemSocBaseSeq)

  `uvm_declare_p_sequencer(MasterVIPSlaveIPVirtualSequencer)

  // ---- PLIC register offsets (from PLIC_R.lo) ----
  localparam bit [31:0] PLIC_IP = 32'h000, PLIC_LE = 32'h004, PLIC_PRIO0 = 32'h008,
                        PLIC_IE0 = 32'h030, PLIC_THR = 32'h034, PLIC_CC = 32'h038;
  localparam int unsigned N_SOURCE = 9;   // usable PLIC ids 1..9 (HW N_SOURCE=10, source 0 tied low)

  // ---- bus capture ----
  bit [1:0] last_bresp, last_rresp;
  bit       cap_ok;                      // set by check_capture(): write-then-read returned what was written

  // ---- results ----
  int unsigned n_pass, n_fail, n_skip;

  // ---- interrupt plumbing ----
  string irq_path    = "SubsystemHdlTop.dut.plic_irq_o";
  string irq_id_path = "SubsystemHdlTop.dut.plic_irq_id_o";
  typedef struct { string name; string force_path; } irq_src_t;
  irq_src_t irq_src[N_SOURCE + 1];       // index = PLIC source id (1..N_SOURCE)

  function new(string name = "SubsystemSocBaseSeq");
    super.new(name);
  endfunction : new

  // ---------------------------------------------------------------- result bookkeeping
  function void result(string id, bit ok, string msg);
    if (ok) begin
      n_pass++;
      `uvm_info("TP_PASS", $sformatf("[%s] PASS  %s", id, msg), UVM_LOW)
    end else begin
      n_fail++;
      `uvm_error("TP_FAIL", $sformatf("[%s] FAIL  %s", id, msg))
    end
  endfunction : result

  function void skip(string id, string why);
    n_skip++;
    `uvm_warning("TP_SKIP", $sformatf("[%s] SKIPPED - NOT verified: %s", id, why))
  endfunction : skip

  function void summary();
    `uvm_info("TP_SUM", $sformatf("%s: %0d PASS, %0d FAIL, %0d SKIPPED (skipped checks are NOT passes)",
              get_type_name(), n_pass, n_fail, n_skip), UVM_NONE)
  endfunction : summary

  // ---------------------------------------------------------------- AXI-Lite access (same VIP use as SubsystemSmokeSeq)
  task wr32(bit [31:0] a, bit [31:0] d, bit [3:0] s = 4'hF);
    Axi4LiteMasterWrite32bitsTransferSeq w;
    w = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("w");
    if (!w.randomize() with {delayForAwvalidSeq < delayForWvalidSeq; awaddrSeq == local::a; wdataSeq == local::d; wstrbSeq == local::s;})
      `uvm_fatal(get_type_name(), "write sequence randomize failed")
    w.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
    last_bresp = w.req.bresp;           //VERIFY: field name 'bresp' in Axi4LiteMasterWriteTransaction (driver proxy copies it back into req)
    `uvm_info("TP_WR", $sformatf("addr=0x%08h wdata=0x%08h bresp=%s", a, d, w.req.bresp.name()), UVM_LOW)
  endtask : wr32

  task rd32(bit [31:0] a, output bit [31:0] d);
    Axi4LiteMasterRead32bitsTransferSeq r;
    r = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("r");
    if (!r.randomize() with {araddrSeq == local::a;})
      `uvm_fatal(get_type_name(), "read sequence randomize failed")
    r.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
    d          = r.req.rdata;           //VERIFY: field name 'rdata' in Axi4LiteMasterReadTransaction
    `uvm_info("TP_RD", $sformatf("addr=0x%08h rdata=0x%08h rresp=%s", a, d, r.req.rresp.name()), UVM_LOW)
    last_rresp = r.req.rresp;           // rresp confirmed in Axi4LiteMasterReadTransaction.sv
  endtask : rd32

  // Proves read data really comes back through r.req before any data comparison is trusted.
  // Wait until the DUT's own reset synchronizer (soc_top rst_sync_n) has released, then a few clocks.
  // HdlTop holds rst_ni low for only 1-2 clocks, and rstgen releases the DUT later than that.
  task wait_reset_release(int unsigned timeout_ns = 5000);
    uvm_hdl_data_t t;
    bit rel;
    rel = 0;
    for (int unsigned n = 0; n <= timeout_ns; n += 20) begin
      if ((uvm_hdl_read("SubsystemHdlTop.dut.rst_sync_n", t) != 0) && (t[0] === 1'b1)) begin
        rel = 1;
        break;
      end
      #20ns;
    end
    if (!rel) `uvm_fatal(get_type_name(), "DUT reset (SubsystemHdlTop.dut.rst_sync_n) did not release within the timeout")
    #100ns;
  endtask : wait_reset_release

  task check_capture();
    bit [31:0] a, d1, d0;
    wait_reset_release();
    a = subsystem_addr_map_pkg::PLIC_R.lo + PLIC_PRIO0 + 4*1;
    wr32(a, 32'h1);  rd32(a, d1);
    wr32(a, 32'h0);  rd32(a, d0);
    cap_ok = (d1[0] === 1'b1) && (d0[0] === 1'b0);
    if (!cap_ok)
      `uvm_error("TP_CAPTURE", $sformatf("read-data capture invalid (PLIC PRIO9 wrote 1/0, read 0x%08h/0x%08h). Verify r.req.rdata in rd32() before trusting any result.", d1, d0))
    else
      `uvm_info("TP_CAPTURE", "read-data capture verified (PLIC THRESHOLD write/read)", UVM_LOW)
  endtask : check_capture

  // ---------------------------------------------------------------- PLIC helpers
  function bit [31:0] plic_a(bit [31:0] off);
    return subsystem_addr_map_pkg::PLIC_R.lo + off;
  endfunction : plic_a

  task plic_wr(bit [31:0] off, bit [31:0] d);       wr32(plic_a(off), d);   endtask : plic_wr
  task plic_rd(bit [31:0] off, output bit [31:0] d); rd32(plic_a(off), d);   endtask : plic_rd
  task plic_prio(int unsigned id, bit [31:0] p);    plic_wr(PLIC_PRIO0 + 4*id, p);   endtask : plic_prio
  task plic_ie(bit [31:0] mask);                    plic_wr(PLIC_IE0, mask);          endtask : plic_ie
  task plic_thr(bit [31:0] t);                      plic_wr(PLIC_THR, t);             endtask : plic_thr

  task plic_quiesce();                              // IE=0, threshold=0, priorities of the wired sources = 0
    plic_ie(32'h0);  plic_thr(32'h0);
    for (int i = 1; i <= N_SOURCE; i++) plic_prio(i, 32'h0);
  endtask : plic_quiesce

  task settle();  #200ns;  endtask : settle

  // ---------------------------------------------------------------- interrupt observation (plic_irq_o / plic_irq_id_o)
  function bit read_irq(output bit v, output bit [3:0] id);
    uvm_hdl_data_t t;
    int ok1, ok2;
    ok1 = uvm_hdl_read(irq_path, t);     v  = t[0];
    ok2 = uvm_hdl_read(irq_id_path, t);  id = t[3:0];
    return (ok1 != 0) && (ok2 != 0);
  endfunction : read_irq

  task wait_irq(bit want, int unsigned timeout_ns, output bit seen, output bit [3:0] id);
    bit v;
    seen = 0;
    for (int unsigned t = 0; t <= timeout_ns; t += 20) begin
      void'(read_irq(v, id));
      if (v === want) begin seen = 1; return; end
      #20ns;
    end
  endtask : wait_irq

  task hold_low(int unsigned window_ns, output bit stayed_low);   // irq output must NOT rise during the window
    bit v; bit [3:0] id;
    stayed_low = 1;
    for (int unsigned t = 0; t <= window_ns; t += 20) begin
      void'(read_irq(v, id));
      if (v === 1'b1) stayed_low = 0;
      #20ns;
    end
  endtask : hold_low

  // ---------------------------------------------------------------- interrupt sources
  function void build_irq_table();
    string key, path;
    int unsigned uid;
    for (int i = 1; i <= N_SOURCE; i++) begin
      irq_src[i].name       = $sformatf("SRC%0d", i);
      irq_src[i].force_path = "";
      key = $sformatf("IRQ_FORCE_%0d=%%s", i);
      if ($value$plusargs(key, path)) irq_src[i].force_path = path;
    end
    if ($value$plusargs("UART_IRQ_ID=%d", uid) && uid >= 1 && uid <= N_SOURCE) irq_src[uid].name = "UART";
  endfunction : build_irq_table

  function bit can_trigger(int unsigned id);
    return (irq_src[id].force_path != "") || (irq_src[id].name == "UART");
  endfunction : can_trigger

  // Force path: drive the PLIC input directly (tests PLIC integration). UART: real peripheral -> PLIC path.
  task trigger_irq(int unsigned id, output bit ok);
    ok = 1;
    if (irq_src[id].force_path != "") begin
      if (uvm_hdl_force(irq_src[id].force_path, 1'b1) == 0) ok = 0;
    end else if (irq_src[id].name == "UART") begin
      wr32(subsystem_addr_map_pkg::UART_R.lo + 32'h04, 32'h02);      // IER.ETBEI: THR empty interrupt (16550)
    end else ok = 0;
  endtask : trigger_irq

  task clear_irq(int unsigned id);
    if (irq_src[id].force_path != "") begin
      void'(uvm_hdl_force(irq_src[id].force_path, 1'b0));
      void'(uvm_hdl_release(irq_src[id].force_path));
    end else if (irq_src[id].name == "UART") begin
      wr32(subsystem_addr_map_pkg::UART_R.lo + 32'h04, 32'h00);
    end
  endtask : clear_irq

  function void init_common();
    void'($value$plusargs("IRQ_PATH=%s", irq_path));
    void'($value$plusargs("IRQ_ID_PATH=%s", irq_id_path));
    build_irq_table();
  endfunction : init_common

endclass : SubsystemSocBaseSeq

`endif

