#!/usr/bin/env python3
"""
patch_just_completed_probe.py
Adds `just_completed` as a whitebox probe signal on the interface,
mirroring the existing fsm_state probe, so DataBus_AXI4Lite_monitor.sv's
reference to vif.mon_cb.just_completed compiles.

Fixes:
  1. if.sv     : declare `logic just_completed;`, add as `input` to both
                 cb and mon_cb clocking blocks.
  2. tb_top.sv : hierarchically wire vif.just_completed = dut.just_completed,
                 right next to the existing fsm_state wiring.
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
# 1) DataBus_AXI4Lite_if.sv
# ---------------------------------------------------------------

if_replacements = [
    (
        "    // ---------------- Whitebox FSM probe (coverage only) -------\n"
        "    logic [2:0]   fsm_state;",

        "    // ---------------- Whitebox FSM probe (coverage only) -------\n"
        "    logic [2:0]   fsm_state;\n"
        "    // ---------------- Whitebox just_completed probe (monitor use) ----\n"
        "    logic         just_completed;",

        "declare just_completed signal"
    ),
    (
        "        input  axi_wdata, axi_wstrb, axi_wvalid;\n"
        "        input  axi_rready, axi_bready;\n"
        "        input  fsm_state;\n"
        "    endclocking",

        "        input  axi_wdata, axi_wstrb, axi_wvalid;\n"
        "        input  axi_rready, axi_bready;\n"
        "        input  fsm_state;\n"
        "        input  just_completed;\n"
        "    endclocking",

        "add just_completed to cb clocking block"
    ),
    (
        "        input axi_wdata, axi_wstrb, axi_wvalid;\n"
        "        input axi_rready, axi_bready;\n"
        "        input fsm_state;\n"
        "    endclocking",

        "        input axi_wdata, axi_wstrb, axi_wvalid;\n"
        "        input axi_rready, axi_bready;\n"
        "        input fsm_state;\n"
        "        input just_completed;\n"
        "    endclocking",

        "add just_completed to mon_cb clocking block"
    ),
]

patch_file("DataBus_AXI4Lite_if.sv", if_replacements)


# ---------------------------------------------------------------
# 2) DataBus_AXI4Lite_tb_top.sv
# ---------------------------------------------------------------

tb_top_replacements = [
    (
        "    assign vif.fsm_state = dut.state;",

        "    assign vif.fsm_state = dut.state;\n"
        "    assign vif.just_completed = dut.just_completed;",

        "wire just_completed whitebox probe (line ~46)"
    ),
]

patch_file("DataBus_AXI4Lite_tb_top.sv", tb_top_replacements)

print("\nDone. just_completed is now a whitebox probe, wired the same way as fsm_state.")
print("Next: recompile and rerun the regression.")
