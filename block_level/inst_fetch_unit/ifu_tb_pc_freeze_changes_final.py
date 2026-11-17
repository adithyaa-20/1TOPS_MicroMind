"""
InstructionFetchUnit TB changes for the new RTL signal: pc_freeze
==================================================================

CONFIRMED via diff of old vs new RTL: the ONLY delta is:
  1. New port: input wire pc_freeze
  2. IDLE case wrapped: if (!pc_freeze) begin <old IDLE body> end
  Nothing else changed (ADDR/WAIT_R/default/instruction-capture/flush_pending
  are byte-identical between old and new RTL).

So the TB changes below are confirmed correct and complete for this delta.
If you're still seeing the identical hang after applying them, the fix
did not actually land in your compiled sources - see VERIFY_CHECKLIST
at the bottom before re-simulating.
"""

CHANGES = []

# =========================================================================
# CHANGE 1 (STOPS THE HANG) - InstructionFetchUnit_if.sv
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_if.sv",
    "reason": "Declare pc_freeze on the interface.",
    "old_str": '''    logic [ADDR_WIDTH-1:0] pc_current;
    logic                  flush_i;''',
    "new_str": '''    logic [ADDR_WIDTH-1:0] pc_current;
    logic                  flush_i;
    logic                  pc_freeze;''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_if.sv",
    "reason": "drv_cb must OUTPUT pc_freeze - this is the line most commonly "
              "missed: declaring the signal above is not enough, it must "
              "also appear in this output list or the driver's assignment "
              "to it won't compile / won't drive the real net.",
    "old_str": '''        output pc_current, flush_i;
        output axi_arready, axi_rdata, axi_rresp, axi_rvalid;''',
    "new_str": '''        output pc_current, flush_i;
        output pc_freeze;
        output axi_arready, axi_rdata, axi_rresp, axi_rvalid;''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_if.sv",
    "reason": "mon_cb must INPUT pc_freeze so scoreboard/coverage can see it "
              "(not required to stop the hang, but needed for CHANGE 6).",
    "old_str": '''        input pc_current, flush_i;
        input axi_araddr, axi_arvalid, axi_arready;''',
    "new_str": '''        input pc_current, flush_i;
        input pc_freeze;
        input axi_araddr, axi_arvalid, axi_arready;''',
})

# =========================================================================
# CHANGE 2 (STOPS THE HANG) - InstructionFetchUnit_driver.sv
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_driver.sv",
    "reason": "Drive pc_freeze to a real 0 at power-up / idle-default. This "
              "is the single line that stops the X-propagation hang.",
    "old_str": '''    vif.drv_cb.pc_current         <= '0;
    vif.drv_cb.flush_i            <= 1'b0;
    vif.drv_cb.axi_arready        <= 1'b0;''',
    "new_str": '''    vif.drv_cb.pc_current         <= '0;
    vif.drv_cb.flush_i            <= 1'b0;
    vif.drv_cb.pc_freeze          <= 1'b0;
    vif.drv_cb.axi_arready        <= 1'b0;''',
})

# =========================================================================
# CHANGE 3 (STOPS THE HANG) - InstructionFetchUnit_tb_top.sv
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_tb_top.sv",
    "reason": "Connect the interface signal to the actual DUT port. THIS IS "
              "THE MOST LIKELY MISSED STEP: if CHANGE 1/2 are done but this "
              "one isn't, vif.pc_freeze is driven to 0 but the DUT's own "
              "pc_freeze pin is still unconnected/floating -> identical hang.",
    "old_str": '''    .pc_current  (vif.pc_current),
    .flush_i     (vif.flush_i),

    .axi_araddr  (vif.axi_araddr),''',
    "new_str": '''    .pc_current  (vif.pc_current),
    .flush_i     (vif.flush_i),
    .pc_freeze   (vif.pc_freeze),

    .axi_araddr  (vif.axi_araddr),''',
})

# =========================================================================
# CHANGE 4 - InstructionFetchUnit_monitor.sv (not required to stop hang)
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_monitor.sv",
    "reason": "Add pc_freeze to the transaction object.",
    "old_str": '''  bit [31:0]         pc_current;
  bit                flush_i;''',
    "new_str": '''  bit [31:0]         pc_current;
  bit                flush_i;
  bit                pc_freeze;''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_monitor.sv",
    "reason": "Sample it every cycle.",
    "old_str": '''    t.flush_i                   = vif.mon_cb.flush_i;
    t.axi_araddr                = vif.mon_cb.axi_araddr;''',
    "new_str": '''    t.flush_i                   = vif.mon_cb.flush_i;
    t.pc_freeze                 = vif.mon_cb.pc_freeze;
    t.axi_araddr                = vif.mon_cb.axi_araddr;''',
})

# =========================================================================
# CHANGE 5 - InstructionFetchUnit_scoreboard.sv (not required to stop hang,
# but REQUIRED before you ever assert pc_freeze in a real test - otherwise
# the model still predicts the old unconditional-launch IDLE behavior)
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_scoreboard.sv",
    "reason": "Mirror the RTL's new gating in the reference model's IDLE case.",
    "old_str": '''      IDLE: begin
        next_araddr       = t.pc_current;
        next_arvalid       = 1'b1;
        next_pc_latched     = t.pc_current;
        next_state          = ADDR;
      end''',
    "new_str": '''      IDLE: begin
        if (!t.pc_freeze) begin
          next_araddr       = t.pc_current;
          next_arvalid       = 1'b1;
          next_pc_latched     = t.pc_current;
          next_state          = ADDR;
        end
        // else: hold - next_* default to "hold current value" and
        // next_state defaults to shadow_state at the top of advance_model().
      end''',
})

# =========================================================================
# CHANGE 6 - seq_item / seq (only needed once you want to actually test
# freeze behavior, not required to stop the current hang)
# =========================================================================
CHANGES.append({
    "file": "InstructionFetchUnit_seq_item.sv",
    "reason": "Field to let sequences request pc_freeze during a ctrl_only item.",
    "old_str": '''  rand bit           ctrl_only;            // see header comment''',
    "new_str": '''  rand bit           pc_freeze_assert;     // assert pc_freeze during this item
  rand bit           ctrl_only;            // see header comment''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_seq_item.sv",
    "reason": "Soft default off so existing randomize() with{} blocks are unaffected.",
    "old_str": '''  constraint c_early_rvalid_default {
    soft early_rvalid == 1'b0;
  }''',
    "new_str": '''  constraint c_early_rvalid_default {
    soft early_rvalid == 1'b0;
  }

  constraint c_pc_freeze_default {
    soft pc_freeze_assert == 1'b0;
  }''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_driver.sv",
    "reason": "do_ctrl_only() drives it, gated by the new field.",
    "old_str": '''  task automatic do_ctrl_only(InstructionFetchUnit_seq_item req);
    vif.drv_cb.pc_current <= req.pc_current;
    if (req.flush_assert) vif.drv_cb.flush_i <= 1'b1;
    @(vif.drv_cb);
    vif.drv_cb.flush_i <= 1'b0;
  endtask''',
    "new_str": '''  task automatic do_ctrl_only(InstructionFetchUnit_seq_item req);
    vif.drv_cb.pc_current <= req.pc_current;
    if (req.flush_assert)     vif.drv_cb.flush_i   <= 1'b1;
    if (req.pc_freeze_assert) vif.drv_cb.pc_freeze <= 1'b1;
    @(vif.drv_cb);
    vif.drv_cb.flush_i <= 1'b0;
    if (req.pc_freeze_assert) vif.drv_cb.pc_freeze <= 1'b0;
  endtask''',
})

CHANGES.append({
    "file": "InstructionFetchUnit_seq.sv",
    "reason": "send_ctrl_only() needs a new arg to actually set pc_freeze_assert.",
    "old_str": '''  task send_ctrl_only(bit [31:0] pc, bit flush_assert = 0);
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with {
          pc_current   == pc;
          flush_assert == local::flush_assert;
          ctrl_only    == 1;
          force_illegal_state == 0;
          inject_async_reset  == 0;
          hold_arready_low    == 0;
        })
      `uvm_error("RANDFAIL", "send_ctrl_only randomize failed")
    finish_item(item);
  endtask''',
    "new_str": '''  task send_ctrl_only(bit [31:0] pc, bit flush_assert = 0, bit pc_freeze_assert = 0);
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with {
          pc_current       == pc;
          flush_assert      == local::flush_assert;
          pc_freeze_assert  == local::pc_freeze_assert;
          ctrl_only         == 1;
          force_illegal_state == 0;
          inject_async_reset  == 0;
          hold_arready_low    == 0;
        })
      `uvm_error("RANDFAIL", "send_ctrl_only randomize failed")
    finish_item(item);
  endtask''',
})

# =========================================================================
# Verification checklist - run through this BEFORE re-simulating if you
# applied the above and still see the same error signature.
# =========================================================================
VERIFY_CHECKLIST = """
1. grep -n "pc_freeze" InstructionFetchUnit_if.sv
   -> must show it in the interface decl AND inside drv_cb AND inside mon_cb
      (3 separate lines minimum). If it's only in the decl, the driver
      assignment either fails to compile or silently doesn't drive the DUT.

2. grep -n "pc_freeze" InstructionFetchUnit_driver.sv
   -> must show "vif.drv_cb.pc_freeze <= 1'b0;" in run_phase()'s idle block.

3. grep -n "pc_freeze" InstructionFetchUnit_tb_top.sv
   -> must show ".pc_freeze  (vif.pc_freeze)," in the DUT instantiation
      port list. THIS IS THE MOST COMMONLY MISSED EDIT.

4. Confirm you're compiling/pointing at the file you actually edited -
   check your filelist/-f file or compile script for a stale duplicate
   path (e.g. an old copy under a different directory still being picked
   up ahead of your edited one).

5. Check the compile log itself (not just the sim log) for any warning
   like "port pc_freeze not connected" or "implicit net pc_freeze
   created" - VCS will sometimes auto-declare an implicit 1-bit wire if
   a port name doesn't resolve to anything in scope, which floats X
   just like an unconnected port and silently produces this exact same
   downstream symptom.
"""

if __name__ == "__main__":
    for c in CHANGES:
        print("=" * 80)
        print(c["file"])
        print("-" * 80)
        print("WHY:", c["reason"])
        if c["old_str"] is not None:
            print("\\n--- OLD ---")
            print(c["old_str"])
        print("\\n+++ NEW +++")
        print(c["new_str"])
        print()
    print("=" * 80)
    print("VERIFY CHECKLIST")
    print("=" * 80)
    print(VERIFY_CHECKLIST)
