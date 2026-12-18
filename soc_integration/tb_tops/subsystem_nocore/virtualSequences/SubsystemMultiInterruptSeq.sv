`ifndef SUBSYSTEMMULTIINTERRUPTSEQ_INCLUDED_
`define SUBSYSTEMMULTIINTERRUPTSEQ_INCLUDED_

// =============================================================================
// SubsystemMultiInterruptSeq  -  P1, test plan section 6.6
//   6.6.12 multiple interrupt sources represented correctly (raised one after the other)
//   6.6.13 simultaneous interrupts (raised in the same time step; needs >= 2 sources with +IRQ_FORCE_<id>)
//   6.6.14 interrupt source isolation (one source raised: no other pending bit appears)
//   Equal-priority tie-break is only REPORTED (spec decision pending), never failed.
// Base behaviour per source is SubsystemInterruptSeq; this file uses its helpers via SubsystemSocBaseSeq.
// =============================================================================
class SubsystemMultiInterruptSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemMultiInterruptSeq)

  int unsigned trig[$];                    // ids that can be triggered
  int unsigned force_ids[$];               // ids that can be forced (zero-time)
  int unsigned prio_of[int unsigned];

  function new(string name = "SubsystemMultiInterruptSeq");
    super.new(name);
  endfunction : new

  // Enable all given sources with distinct priorities (1..7), threshold 0.
  task program_priorities(int unsigned ids[$]);
    bit [31:0] mask;
    mask = 0;
    plic_quiesce();
    foreach (ids[k]) begin
      prio_of[ids[k]] = 1 + (k % 7);
      plic_prio(ids[k], prio_of[ids[k]]);
      mask |= (32'h1 << ids[k]);
    end
    plic_ie(mask);
    plic_thr(32'h0);
  endtask : program_priorities

  // Claim loop: every source delivered once, priority never increases, ends with claim == 0.
  task claim_all(string tid, int unsigned ids[$]);
    bit [31:0] c;
    int unsigned order[$];
    bit seen_id[int unsigned];
    bit dup, unknown, ordered, in_set;
    int unsigned guard;

    for (guard = 0; guard <= ids.size() + 1; guard++) begin
      plic_rd(PLIC_CC, c);
      if (c == 0) break;
      order.push_back(c);
      clear_irq(c);
      plic_wr(PLIC_CC, c);
    end
    dup = 0; unknown = 0; ordered = 1;
    foreach (order[i]) begin
      in_set = 0;
      foreach (ids[k]) if (ids[k] == order[i]) in_set = 1;
      if (!in_set) unknown = 1;
      if (seen_id.exists(order[i])) dup = 1;
      seen_id[order[i]] = 1;
      if (i > 0 && in_set && prio_of.exists(order[i]) && prio_of.exists(order[i-1]) && prio_of[order[i]] > prio_of[order[i-1]])
        ordered = 0;
    end
    result(tid, order.size() == ids.size(), $sformatf("%0d of %0d raised sources claimed", order.size(), ids.size()));
    result(tid, !dup && !unknown,           "each source claimed once, no unexpected id");
    result(tid, ordered,                    "claims delivered in non-increasing priority order");
    plic_rd(PLIC_CC, c);
    result(tid, c === 32'h0, "claim returns 0 once all sources are served");
  endtask : claim_all

  task body();
    bit ok, seen;
    bit [3:0] id;
    bit [31:0] ip, expect_mask, c;
    int unsigned order[$];

    init_common();
    check_capture();
    if (!cap_ok) begin result("6.6.x", 1'b0, "read-data capture not verified"); summary(); return; end

    for (int unsigned s = 1; s <= N_SOURCE; s++) begin
      if (can_trigger(s)) trig.push_back(s);
      if (irq_src[s].force_path != "") force_ids.push_back(s);
    end

    // ---------------------------------------------------------------- 6.6.14 isolation, one source at a time
    foreach (trig[k]) begin
      plic_quiesce();
      trigger_irq(trig[k], ok);
      settle();
      plic_rd(PLIC_IP, ip);
      result("6.6.14", ip === (32'h1 << trig[k]),
             $sformatf("only source %0d raised: pending 0x%08h, no unrelated source pending", trig[k], ip));
      plic_prio(trig[k], 1);  plic_ie(32'h1 << trig[k]);  settle();
      plic_rd(PLIC_CC, c);    // claim clears the pending bit
      result("6.6.14", c === trig[k], $sformatf("source %0d claimed with id %0d", trig[k], c));
      clear_irq(trig[k]);  settle();
      plic_wr(PLIC_CC, trig[k]);
    end
    if (trig.size() == 0) result("6.6.14", 1'b0, "no triggerable source: isolation NOT demonstrated");

    // ---------------------------------------------------------------- 6.6.12 multiple sources, raised one after the other
    if (trig.size() < 2) begin
      skip("6.6.12", $sformatf("needs >= 2 triggerable sources, have %0d", trig.size()));
    end else begin
      program_priorities(trig);
      expect_mask = 0;
      foreach (trig[k]) begin
        trigger_irq(trig[k], ok);
        expect_mask |= (32'h1 << trig[k]);
      end
      settle();
      plic_rd(PLIC_IP, ip);
      result("6.6.12", ip === expect_mask, $sformatf("all %0d sources pending together: IP=0x%08h expect 0x%08h", trig.size(), ip, expect_mask));
      claim_all("6.6.12", trig);
      settle();
      wait_irq(1'b0, 400, seen, id);
      result("6.6.12", seen, "plic_irq_o low after every source is claimed and completed");
    end

    // ---------------------------------------------------------------- 6.6.13 simultaneous (same time step, force paths only)
    if (force_ids.size() < 2) begin
      skip("6.6.13", $sformatf("needs >= 2 sources with +IRQ_FORCE_<id>, have %0d (bus-triggered sources cannot fire in the same time step)", force_ids.size()));
    end else begin
      program_priorities(force_ids);
      expect_mask = 0;
      foreach (force_ids[k]) begin
        automatic int unsigned fid = force_ids[k];
        expect_mask |= (32'h1 << fid);
        fork
          begin bit fok; trigger_irq(fid, fok); end
        join_none
      end
      wait fork;
      settle();
      plic_rd(PLIC_IP, ip);
      result("6.6.13", ip === expect_mask, $sformatf("%0d simultaneous sources pending: IP=0x%08h expect 0x%08h", force_ids.size(), ip, expect_mask));
      claim_all("6.6.13", force_ids);

      // equal priority: report only
      plic_quiesce();
      begin
        bit [31:0] m;
        m = 0;
        foreach (force_ids[k]) begin plic_prio(force_ids[k], 32'h3); m |= (32'h1 << force_ids[k]); end
        plic_ie(m);
        foreach (force_ids[k]) trigger_irq(force_ids[k], ok);
        settle();
        plic_rd(PLIC_CC, c);
        `uvm_info("TP_INFO", $sformatf("[6.6.13] equal priority tie-break: first claim = source %0d (set = %0p). Confirm against the spec; not judged here.", c, force_ids), UVM_NONE)
        clear_irq(c);  plic_wr(PLIC_CC, c);
        foreach (force_ids[k]) clear_irq(force_ids[k]);
        settle();
        for (int g = 0; g <= force_ids.size(); g++) begin plic_rd(PLIC_CC, c); if (c == 0) break; plic_wr(PLIC_CC, c); end
      end
    end

    plic_quiesce();
    summary();
  endtask : body

endclass : SubsystemMultiInterruptSeq

`endif

