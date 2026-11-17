#!/usr/bin/env python3
"""
patch_stall_d_v3.py
Patches req_monitor and assertion module for the stall_d RTL change:

  new: reg just_completed;  // 1-cycle-delayed pulse after AXI handshake completes
       assign stall_d = (state != IDLE) || ((mem_r || mem_wr) && !just_completed);

Fixes:
  1. monitor.sv line ~105 : back-to-back same-cycle trigger must NOT fire on the
     just_completed release cycle, where mem_r/mem_wr are stale-high from the
     already-captured transaction (IE hasn't advanced yet). Without this guard,
     the monitor spawns a phantom duplicate req_mon_item for a request that
     isn't actually new.
  2. assertion.sv A12    : relax to allow stall_d high on same-cycle IDLE
     dispatch (unchanged rationale from the previous stall_d revision).

NOT included in this script (need tb_top.sv / if.sv confirmation first):
  - Adding `just_completed` as a whitebox probe signal on
    DataBus_AXI4Lite_if.sv (both cb and mon_cb clocking blocks), mirroring
    how fsm_state is already exposed.
  - Hierarchically wiring vif.just_completed = dut.just_completed in
    DataBus_AXI4Lite_tb_top.sv, mirroring the existing fsm_state wiring.

  Line 60 (primary transaction-start trigger) does NOT need this guard:
  it only executes when waiting_complete==0 entering the cycle, which never
  coincides with the just_completed release cycle (that cycle is always
  handled by the "else" branch, since waiting_complete is still 1 there).

A07 requires NO change for this RTL revision: (state != IDLE) unconditionally
forces stall_d = 1 in the just_completed formulation, unlike the earlier
ternary look-ahead version.
"""

def patch_file(path, replacements):
    with open(path, "r") as f:
        content = f.read()

    for old, new, desc in replacements:
        count = content.count(old)
        assert count == 1, f"[{path}] expected 1 occurrence of pattern for '{desc}', found {count}"
        content = content.replace(old, new)
        print(f"[{path}] patched: {desc}")

    with open(path, "w") as f:
        f.write(content)


# ---------------------------------------------------------------
# 1) DataBus_AXI4Lite_monitor.sv
#    Guard the back-to-back same-cycle trigger against the
#    just_completed release cycle (stale mem_r/mem_wr).
# ---------------------------------------------------------------

monitor_replacements = [
    (
        "                        // same-cycle check: a back-to-back request may already be\n"
        "                        // asserted on this exact IDLE cycle\n"
        "                        if ((vif.mon_cb.fsm_state == 3'd0) && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",

        "                        // same-cycle check: a back-to-back request may already be\n"
        "                        // asserted on this exact IDLE cycle. Exclude the\n"
        "                        // just_completed release cycle, where mem_r/mem_wr are\n"
        "                        // stale-high from the transaction we just captured above\n"
        "                        // (IE has not advanced yet) -- without this guard we'd\n"
        "                        // spawn a phantom duplicate item for a non-new request.\n"
        "                        if ((vif.mon_cb.fsm_state == 3'd0) && !vif.mon_cb.just_completed &&\n"
        "                            (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",

        "back-to-back trigger: guard against just_completed stale mem_r/mem_wr"
    ),
]

patch_file("DataBus_AXI4Lite_monitor.sv", monitor_replacements)


# ---------------------------------------------------------------
# 2) DataBus_AXI4Lite_assertion.sv
#    A12: allow stall_d high on same-cycle IDLE dispatch.
#    (A07 needs no change for this RTL revision -- verified above.)
# ---------------------------------------------------------------

assertion_replacements = [
    (
        "    a_no_new_req_while_busy: assert property (\n"
        "        @(posedge clk) disable iff (!rst_n)\n"
        "        stall_d |-> (fsm_state != IDLE)\n"
        "    ) else `uvm_error(\"SVA_A12\", \"FSM sampled a new request while stall_d was asserted\")",

        "    a_no_new_req_while_busy: assert property (\n"
        "        @(posedge clk) disable iff (!rst_n)\n"
        "        stall_d |-> ((fsm_state != IDLE) || mem_r || mem_wr)\n"
        "    ) else `uvm_error(\"SVA_A12\", \"FSM sampled a new request while stall_d was asserted\")",

        "A12: allow stall_d high on same-cycle IDLE dispatch"
    ),
]

patch_file("DataBus_AXI4Lite_assertion.sv", assertion_replacements)

print("\nDone. REMAINING MANUAL STEPS before this compiles/passes:")
print("  1. Add `logic just_completed;` to DataBus_AXI4Lite_if.sv and list it as")
print("     `input just_completed;` in BOTH the cb and mon_cb clocking blocks.")
print("  2. Wire it in DataBus_AXI4Lite_tb_top.sv the same way fsm_state is wired")
print("     (hierarchical reference to dut.just_completed).")
print("  Send me `grep -n \"fsm_state\\|dut\\.\" DataBus_AXI4Lite_tb_top.sv` and I'll")
print("  give you the exact str_replace patch for both files.")
