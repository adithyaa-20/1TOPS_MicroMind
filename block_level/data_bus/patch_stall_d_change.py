#!/usr/bin/env python3
"""
patch_stall_d_change.py
Patches req_monitor and assertion module for the stall_d RTL change:
  old: assign stall_d = (state != IDLE);
  new: assign stall_d = (state != IDLE) || (mem_r || mem_wr);

Fixes:
  1. monitor.sv line ~60  : transaction-start trigger (stall_d proxy -> fsm_state==3'd0 proxy)
  2. monitor.sv line ~105 : back-to-back same-cycle trigger (same fix)
  3. assertion.sv A12     : relax to allow stall_d high on same-cycle IDLE dispatch

NOTE: IDLE symbol not visible in monitor.sv/data_bus_pkg.sv scope
(confirmed via grep), so raw encoding 3'd0 is used instead, matching
localparam IDLE = 3'd0 in DataBus_AXI4Lite RTL.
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
# 1 & 2) DataBus_AXI4Lite_monitor.sv
#    Replace stall_d-as-IDLE-proxy with direct fsm_state check
#    against the raw IDLE encoding 3'd0 (IDLE symbol not imported
#    in this scope).
# ---------------------------------------------------------------

monitor_replacements = [
    (
        "                if (!waiting_complete) begin\n"
        "                    if (!vif.mon_cb.stall_d && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",
        "                if (!waiting_complete) begin\n"
        "                    if ((vif.mon_cb.fsm_state == 3'd0) && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",
        "primary transaction-start trigger (stall_d -> fsm_state==IDLE)"
    ),
    (
        "                        // same-cycle check: a back-to-back request may already be\n"
        "                        // asserted on this exact IDLE cycle\n"
        "                        if (!vif.mon_cb.stall_d && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",
        "                        // same-cycle check: a back-to-back request may already be\n"
        "                        // asserted on this exact IDLE cycle\n"
        "                        if ((vif.mon_cb.fsm_state == 3'd0) && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin",
        "back-to-back same-cycle trigger (stall_d -> fsm_state==IDLE)"
    ),
]

patch_file("DataBus_AXI4Lite_monitor.sv", monitor_replacements)


# ---------------------------------------------------------------
# 3) DataBus_AXI4Lite_assertion.sv
#    A12 must allow stall_d==1 while fsm_state==IDLE, since a new
#    request now asserts stall_d combinationally on the dispatch
#    cycle itself. mem_r/mem_wr confirmed already ports (lines 23-24).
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

print("\nAll patches applied successfully.")
