//=============================================================================
// InstructionFetchUnit_seq.sv
// Sequence library. One sequence class per (group of) test case(s) in
// Verif Plan Section 5. Sequence names follow the TC IDs.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_SEQ_SV
`define INSTRUCTIONFETCHUNIT_SEQ_SV

//-----------------------------------------------------------------------
// Base sequence: convenience helpers shared by all derived sequences
//-----------------------------------------------------------------------
class InstructionFetchUnit_base_seq extends uvm_sequence #(InstructionFetchUnit_seq_item);

  `uvm_object_utils(InstructionFetchUnit_base_seq)

  function new(string name = "InstructionFetchUnit_base_seq");
    super.new(name);
  endfunction


  task post_body();
    // Resets cg03 flush-classification state after every root-level
    // sequence, preventing a stale cur_flush_class from a suppressed
    // flush-episode fetch (fetch_valid/fault forced 0 by the RTL while
    // flush_i/flush_pending is set) from bleeding into the next,
    // unrelated sequence's first completing fetch.
    #20;
    InstructionFetchUnit_coverage::reset_flush_state();
  endtask
  task send_fetch(bit [31:0] pc,
                   int unsigned ar_delay = 0,
                   int unsigned r_delay = 0,
                   bit [1:0] rresp = 2'b00,
                   bit flush_assert = 0,
                   int unsigned flush_offset = 0,
                   bit early_rvalid = 0);
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with {
          pc_current   == pc;
          ar_delay     == local::ar_delay;
          r_delay      == local::r_delay;
          rresp        == local::rresp;
          flush_assert == local::flush_assert;
          flush_offset == local::flush_offset;
          early_rvalid == local::early_rvalid;
          ctrl_only    == 0;
          force_illegal_state == 0;
          inject_async_reset  == 0;
          hold_arready_low    == 0;
        })
      `uvm_error("RANDFAIL", "send_fetch randomize failed")
    finish_item(item);
  endtask

  task send_ctrl_only(bit [31:0] pc, bit flush_assert = 0);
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
  endtask

  task send_force_illegal_state(bit [31:0] pc = '0, bit flush_assert = 0);
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    item.pc_current = pc;
    item.flush_assert = flush_assert;
    item.ar_delay = 0; item.r_delay = 0; item.rresp = 2'b00;
    item.ctrl_only = 1;
    item.force_illegal_state = 1;
    item.inject_async_reset = 0;
    item.hold_arready_low = 0;
    finish_item(item);
  endtask

  task send_async_reset();
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    item.pc_current = '0;
    item.flush_assert = 0;
    item.ar_delay = 0; item.r_delay = 0; item.rresp = 2'b00;
    item.ctrl_only = 1;
    item.force_illegal_state = 0;
    item.inject_async_reset = 1;
    item.hold_arready_low = 0;
    `uvm_info("ASYNC_RST_TRACE", $sformatf("time=%0t about to inject async reset", $time), UVM_LOW)
    finish_item(item);

  endtask

  task send_unresponsive_bus(bit [31:0] pc, int unsigned watchdog = 200);
    InstructionFetchUnit_seq_item item = InstructionFetchUnit_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with {
          pc_current == pc;
          ctrl_only  == 0;
          hold_arready_low == 1;
          watchdog_cycles  == local::watchdog;
          force_illegal_state == 0;
          inject_async_reset  == 0;
        })
      `uvm_error("RANDFAIL", "send_unresponsive_bus randomize failed")
    finish_item(item);
  endtask

endclass

//=========================================================================
// 5.1 Sanity
//=========================================================================
class InstructionFetchUnit_sanity_basic_fetch_seq extends InstructionFetchUnit_base_seq;
  `uvm_object_utils(InstructionFetchUnit_sanity_basic_fetch_seq)
  function new(string name = "InstructionFetchUnit_sanity_basic_fetch_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_1000), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

//=========================================================================
// 5.2 Directed
//=========================================================================
class InstructionFetchUnit_dir_basic_okay_seq extends InstructionFetchUnit_base_seq; // TC_DIR_01 (F01-F04)
  `uvm_object_utils(InstructionFetchUnit_dir_basic_okay_seq)
  function new(string name = "InstructionFetchUnit_dir_basic_okay_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_2000), .ar_delay(2), .r_delay(3), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_axi_error_slverr_seq extends InstructionFetchUnit_base_seq; // TC_DIR_02 (F05)
  `uvm_object_utils(InstructionFetchUnit_dir_axi_error_slverr_seq)
  function new(string name = "InstructionFetchUnit_dir_axi_error_slverr_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_2004), .ar_delay(1), .r_delay(1), .rresp(2'b10));
  endtask
endclass

class InstructionFetchUnit_dir_axi_error_decerr_seq extends InstructionFetchUnit_base_seq; // TC_DIR_03 (F05)
  `uvm_object_utils(InstructionFetchUnit_dir_axi_error_decerr_seq)
  function new(string name = "InstructionFetchUnit_dir_axi_error_decerr_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_2008), .ar_delay(1), .r_delay(1), .rresp(2'b11));
  endtask
endclass

//=========================================================================
// TC_DIR_04 (F06) - flush pending during ADDR phase.
//
// FIXED (this revision): the previous version only sent a single follow-up
// fetch with rresp==OKAY, which only ever samples the
// [flush_in_addr, okay] cross bin in cg03_flush_timing. The
// [flush_in_addr] x {decerr, slverr, exokay} bins were left permanently
// uncovered because nothing else in the regression pairs a
// flush-in-ADDR episode with a non-OKAY follow-up response. This version
// sweeps all 4 rresp values, mirroring the pattern already used in
// InstructionFetchUnit_dir_flush_pending_multi_cycle_seq below.
//=========================================================================
class InstructionFetchUnit_dir_flush_in_addr_seq extends InstructionFetchUnit_base_seq; // TC_DIR_04 (F06)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_in_addr_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_in_addr_seq"); super.new(name); endfunction

  // flush pulses before arready (ar_delay=3, flush at offset 1 -> lands in ADDR).
  // The flush-carrying fetch itself never produces a cg03 sample (RTL forces
  // fetch_valid=0 while flush_i/flush_pending is set); the classification
  // bleeds forward and is sampled on the very next fetch's fetch_valid pulse,
  // paired with whatever rresp that follow-up fetch carries - so we sweep
  // rresp on the follow-up to hit all 4 cross bins.
  task flush_in_addr_then_fetch(bit [31:0] pc, bit [1:0] rresp);
    send_fetch(.pc(pc), .ar_delay(3), .r_delay(2), .rresp(2'b00),
               .flush_assert(1), .flush_offset(1));
    send_fetch(.pc(pc + 4), .ar_delay(0), .r_delay(0), .rresp(rresp));
  endtask

  task body();
    flush_in_addr_then_fetch(.pc(32'h0000_3000), .rresp(2'b00)); // okay
    flush_in_addr_then_fetch(.pc(32'h0000_3020), .rresp(2'b01)); // exokay
    flush_in_addr_then_fetch(.pc(32'h0000_3040), .rresp(2'b10)); // slverr
    flush_in_addr_then_fetch(.pc(32'h0000_3060), .rresp(2'b11)); // decerr
  endtask
endclass

//=========================================================================
// TC_DIR_05 (F07) - flush pending during WAIT_R phase.
//
// FIXED (this revision): same issue and same fix as TC_DIR_04 above - only
// rresp==OKAY was ever swept on the follow-up fetch, leaving
// [flush_in_wait_r] x {decerr, slverr, exokay} permanently uncovered in
// cg03_flush_timing. Now sweeps all 4 rresp values.
//=========================================================================
class InstructionFetchUnit_dir_flush_in_wait_r_seq extends InstructionFetchUnit_base_seq; // TC_DIR_05 (F07)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_in_wait_r_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_in_wait_r_seq"); super.new(name); endfunction

  // ar_delay=1 (AR handshake at cyc1), flush at offset 3 -> after AR done,
  // in WAIT_R, before rvalid (r_delay=4). Follow-up fetch's rresp is what
  // actually gets crossed with the bled-forward FLUSH_IN_WAIT_R classification.
  task flush_in_waitr_then_fetch(bit [31:0] pc, bit [1:0] rresp);
    send_fetch(.pc(pc), .ar_delay(1), .r_delay(4), .rresp(2'b00),
               .flush_assert(1), .flush_offset(3));
    send_fetch(.pc(pc + 4), .ar_delay(0), .r_delay(0), .rresp(rresp));
  endtask

  task body();
    flush_in_waitr_then_fetch(.pc(32'h0000_3008), .rresp(2'b00)); // okay
    flush_in_waitr_then_fetch(.pc(32'h0000_3080), .rresp(2'b01)); // exokay
    flush_in_waitr_then_fetch(.pc(32'h0000_30A0), .rresp(2'b10)); // slverr
    flush_in_waitr_then_fetch(.pc(32'h0000_30C0), .rresp(2'b11)); // decerr
  endtask
endclass

//=========================================================================
// TC_DIR_06 (F08) - flush pending across multiple consecutive cycles.
//
// FIXED (earlier revision): the previous version only held flush for one
// pulse via flush_offset (a single-cycle field on send_fetch), which never
// pushed flush_pending_cycles past the coverage model's ">2" threshold, so
// the FLUSH_PENDING_MULTI x rresp cross bins in cg03 were never sampled.
//
// This version holds flush_i high for several consecutive ctrl_only items
// (back-to-back ctrl_only items keep flush_i asserted with no low glitch
// between them - see InstructionFetchUnit_driver::do_ctrl_only), which
// drives flush_pending_cycles past the threshold in the coverage model.
//
// The RTL's Instruction Capture Logic forces both fetch_valid and
// instruction_access_fault to 0 whenever flush_i/flush_pending is set, so
// the FIRST fetch that runs after the hold completes without producing a
// cg03 sample at all - it only serves to clear flush_pending (RTL:
// WAIT_R: if (rvalid&&rready) flush_pending<=0). A SECOND, clean fetch
// right after is what finally triggers cg03's sample, still carrying the
// stale FLUSH_PENDING_MULTI classification (nothing else resets
// cur_flush_class), now paired with whichever rresp we choose - which is
// how we sweep all 4 rresp values across the cross bin.
//=========================================================================
class InstructionFetchUnit_dir_flush_pending_multi_cycle_seq extends InstructionFetchUnit_base_seq; // TC_DIR_06 (F08)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_pending_multi_cycle_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_pending_multi_cycle_seq"); super.new(name); endfunction

  task hold_flush_then_fetch(bit [31:0] pc, bit [1:0] rresp, int unsigned hold_cycles = 4);
    repeat (hold_cycles)
      send_ctrl_only(.pc(pc), .flush_assert(1));
    send_ctrl_only(.pc(pc), .flush_assert(0));
    // Absorber fetch: completes while flush_pending is still latched, so
    // the RTL forces fetch_valid=0 and instruction_access_fault=0 - no cg03
    // sample fires here. Its only job is to clear flush_pending.
    send_fetch(.pc(pc), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    // Now flush_pending is 0, so this fetch completes cleanly and its
    // fetch_valid/fault pulse triggers cg03's sample, still carrying the
    // stale FLUSH_PENDING_MULTI classification, paired with our chosen rresp.
    send_fetch(.pc(pc), .ar_delay(0), .r_delay(0), .rresp(rresp));
  endtask

  task body();
    hold_flush_then_fetch(.pc(32'h0000_3010), .rresp(2'b00)); // okay
    hold_flush_then_fetch(.pc(32'h0000_3014), .rresp(2'b01)); // exokay
    hold_flush_then_fetch(.pc(32'h0000_3018), .rresp(2'b10)); // slverr
    hold_flush_then_fetch(.pc(32'h0000_301C), .rresp(2'b11)); // decerr
  endtask
endclass

class InstructionFetchUnit_dir_back_to_back_fetch_seq extends InstructionFetchUnit_base_seq; // TC_DIR_07 (F09)
  `uvm_object_utils(InstructionFetchUnit_dir_back_to_back_fetch_seq)
  function new(string name = "InstructionFetchUnit_dir_back_to_back_fetch_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_4000), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    send_fetch(.pc(32'h0000_4004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_stall_across_states_seq extends InstructionFetchUnit_base_seq; // TC_DIR_08 (F10)
  `uvm_object_utils(InstructionFetchUnit_dir_stall_across_states_seq)
  function new(string name = "InstructionFetchUnit_dir_stall_across_states_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_4008), .ar_delay(4), .r_delay(4), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_async_reset_midtransaction_seq extends InstructionFetchUnit_base_seq; // TC_DIR_09 (F11)
  `uvm_object_utils(InstructionFetchUnit_dir_async_reset_midtransaction_seq)
  function new(string name = "InstructionFetchUnit_dir_async_reset_midtransaction_seq"); super.new(name); endfunction
  task body();
    // start a fetch that will still be in WAIT_R (rvalid not yet seen) when we
    // asynchronously reset out from underneath it
    fork
      send_fetch(.pc(32'h0000_5000), .ar_delay(1), .r_delay(20), .rresp(2'b00));
    join_none
    #4; // let the FSM reach WAIT_R with rvalid not yet asserted
    send_async_reset();
    send_fetch(.pc(32'h0000_5004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass


class InstructionFetchUnit_dir_async_reset_in_addr_seq extends InstructionFetchUnit_base_seq; // TC_DIR_16
  `uvm_object_utils(InstructionFetchUnit_dir_async_reset_in_addr_seq)
  function new(string name = "InstructionFetchUnit_dir_async_reset_in_addr_seq"); super.new(name); endfunction
  task body();
    fork
      send_fetch(.pc(32'h0000_5100), .ar_delay(20), .r_delay(0), .rresp(2'b00));
    join_none
    #4; // still in ADDR, well before ar_delay=20 elapses
    // FIX: send_async_reset() queued through the sequencer blocks until the
    // forked ar_delay=20 fetch item completes (driver is single-threaded),
    // so the reset only ever landed after state had already returned to
    // IDLE -- ADDR->IDLE was never hit. Calling the driver's static task
    // directly bypasses the item queue, injecting reset truly mid-flight.
    InstructionFetchUnit_driver::inject_async_reset_now();
    send_fetch(.pc(32'h0000_5104), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass
class InstructionFetchUnit_dir_pc_addr_bit_toggle_sweep_seq extends InstructionFetchUnit_base_seq; // TC_DIR_17
  `uvm_object_utils(InstructionFetchUnit_dir_pc_addr_bit_toggle_sweep_seq)
  function new(string name = "InstructionFetchUnit_dir_pc_addr_bit_toggle_sweep_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_00E0), .ar_delay(1), .r_delay(1), .rresp(2'b00));
    send_fetch(.pc(32'h0000_0C04), .ar_delay(1), .r_delay(1), .rresp(2'b00));
    send_fetch(.pc(32'hFFFF_0004), .ar_delay(1), .r_delay(1), .rresp(2'b00));
    send_fetch(.pc(32'h0000_0200), .ar_delay(1), .r_delay(1), .rresp(2'b00));
    send_fetch(.pc(32'h0000_0004), .ar_delay(1), .r_delay(1), .rresp(2'b00));
  endtask
endclass


class InstructionFetchUnit_dir_illegal_state_recovery_seq extends InstructionFetchUnit_base_seq; // TC_DIR_10 (F12)
  `uvm_object_utils(InstructionFetchUnit_dir_illegal_state_recovery_seq)
  function new(string name = "InstructionFetchUnit_dir_illegal_state_recovery_seq"); super.new(name); endfunction
  task body();
    send_force_illegal_state();
    send_fetch(.pc(32'h0000_5008), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_pc_change_midtransaction_seq extends InstructionFetchUnit_base_seq; // TC_DIR_11 (F13)
  `uvm_object_utils(InstructionFetchUnit_dir_pc_change_midtransaction_seq)
  function new(string name = "InstructionFetchUnit_dir_pc_change_midtransaction_seq"); super.new(name); endfunction
  task body();
    fork
      send_fetch(.pc(32'h0000_6000), .ar_delay(2), .r_delay(4), .rresp(2'b00));
    join_none
    #3;
    send_ctrl_only(.pc(32'h0000_6100)); // pc_current changes while transaction outstanding
    #10;
  endtask
endclass

//=========================================================================
// 5.3 Random
//=========================================================================
class InstructionFetchUnit_rand_axi_timing_seq extends InstructionFetchUnit_base_seq; // TC_RAND_01
  `uvm_object_utils(InstructionFetchUnit_rand_axi_timing_seq)
  rand int unsigned num_xfers = 500;
  function new(string name = "InstructionFetchUnit_rand_axi_timing_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    repeat (num_xfers) begin
      item = InstructionFetchUnit_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize() with { ctrl_only == 0; force_illegal_state == 0;
                                    inject_async_reset == 0; hold_arready_low == 0; })
        `uvm_error("RANDFAIL", "random_axi_timing randomize failed")
      finish_item(item);
    end
  endtask
endclass

class InstructionFetchUnit_rand_pc_flush_toggle_seq extends InstructionFetchUnit_base_seq; // TC_RAND_02
  `uvm_object_utils(InstructionFetchUnit_rand_pc_flush_toggle_seq)
  rand int unsigned num_cycles = 2000;
  function new(string name = "InstructionFetchUnit_rand_pc_flush_toggle_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    repeat (num_cycles) begin
      item = InstructionFetchUnit_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize() with { ctrl_only == 1; force_illegal_state == 0;
                                    inject_async_reset == 0; hold_arready_low == 0; })
        `uvm_error("RANDFAIL", "random_pc_flush_toggle randomize failed")
      finish_item(item);
    end
  endtask
endclass

//=========================================================================
// 5.4 Constrained Random
//=========================================================================
class InstructionFetchUnit_crand_weighted_rresp_mix_seq extends InstructionFetchUnit_base_seq; // TC_CRAND_01
  `uvm_object_utils(InstructionFetchUnit_crand_weighted_rresp_mix_seq)
  rand int unsigned num_xfers = 1000;
  function new(string name = "InstructionFetchUnit_crand_weighted_rresp_mix_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    repeat (num_xfers) begin
      item = InstructionFetchUnit_seq_item::type_id::create("item");
      start_item(item);
      // c_rresp_dist constraint (90% OKAY / 5% SLVERR / 5% DECERR-ish split
      // per default distribution defined on the seq_item) drives the mix.
      if (!item.randomize() with { ctrl_only == 0; force_illegal_state == 0;
                                    inject_async_reset == 0; hold_arready_low == 0; })
        `uvm_error("RANDFAIL", "weighted_rresp_mix randomize failed")
      finish_item(item);
    end
  endtask
endclass

class InstructionFetchUnit_crand_bus_latency_and_flush_mix_seq extends InstructionFetchUnit_base_seq; // TC_CRAND_02
  `uvm_object_utils(InstructionFetchUnit_crand_bus_latency_and_flush_mix_seq)
  rand int unsigned num_xfers = 1000;
  function new(string name = "InstructionFetchUnit_crand_bus_latency_and_flush_mix_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    repeat (num_xfers) begin
      item = InstructionFetchUnit_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize() with {
            ctrl_only == 0; force_illegal_state == 0; inject_async_reset == 0; hold_arready_low == 0;
            ar_delay inside {[0:10]};
            r_delay  inside {[0:10]};
            flush_assert dist { 0 := 90, 1 := 10 };
            flush_offset inside {[0:12]};
          })
        `uvm_error("RANDFAIL", "bus_latency_and_flush_mix randomize failed")
      finish_item(item);
    end
  endtask
endclass

//=========================================================================
// 5.5 Corner Cases
//=========================================================================
class InstructionFetchUnit_corn_pc_all_zero_seq extends InstructionFetchUnit_base_seq; // TC_CORN_01
  `uvm_object_utils(InstructionFetchUnit_corn_pc_all_zero_seq)
  function new(string name = "InstructionFetchUnit_corn_pc_all_zero_seq"); super.new(name); endfunction
  task body(); send_fetch(.pc(32'h0000_0000), .ar_delay(1), .r_delay(1), .rresp(2'b00)); endtask
endclass

class InstructionFetchUnit_corn_pc_all_ones_seq extends InstructionFetchUnit_base_seq; // TC_CORN_02
  `uvm_object_utils(InstructionFetchUnit_corn_pc_all_ones_seq)
  function new(string name = "InstructionFetchUnit_corn_pc_all_ones_seq"); super.new(name); endfunction
  task body(); send_fetch(.pc(32'hFFFF_FFFF), .ar_delay(1), .r_delay(1), .rresp(2'b00)); endtask
endclass

class InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq extends InstructionFetchUnit_base_seq; // TC_CORN_03
  `uvm_object_utils(InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq)
  function new(string name = "InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq"); super.new(name); endfunction
  task body();
    // ar_delay=2 -> AR handshake occurs at cycle 2; fire flush on that same cycle
    send_fetch(.pc(32'h0000_7000), .ar_delay(2), .r_delay(2), .rresp(2'b00),
               .flush_assert(1), .flush_offset(2));
    send_fetch(.pc(32'h0000_7004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq extends InstructionFetchUnit_base_seq; // TC_CORN_04
  `uvm_object_utils(InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq)
  function new(string name = "InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq"); super.new(name); endfunction
  task body();
    // ar_delay=1 (AR handshake at cyc1), r_delay=2 -> R handshake at cyc (1+1+2)=4; flush same cycle
    send_fetch(.pc(32'h0000_7008), .ar_delay(1), .r_delay(2), .rresp(2'b00),
               .flush_assert(1), .flush_offset(4));
    send_fetch(.pc(32'h0000_700C), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_corn_back_to_back_flushes_seq extends InstructionFetchUnit_base_seq; // TC_CORN_05
  `uvm_object_utils(InstructionFetchUnit_corn_back_to_back_flushes_seq)
  function new(string name = "InstructionFetchUnit_corn_back_to_back_flushes_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_7010), .ar_delay(1), .r_delay(1), .rresp(2'b00), .flush_assert(1), .flush_offset(0));
    send_fetch(.pc(32'h0000_7014), .ar_delay(1), .r_delay(1), .rresp(2'b00), .flush_assert(1), .flush_offset(0));
    send_fetch(.pc(32'h0000_7018), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_corn_zero_wait_handshakes_seq extends InstructionFetchUnit_base_seq; // TC_CORN_06
  `uvm_object_utils(InstructionFetchUnit_corn_zero_wait_handshakes_seq)
  function new(string name = "InstructionFetchUnit_corn_zero_wait_handshakes_seq"); super.new(name); endfunction
  task body(); send_fetch(.pc(32'h0000_7020), .ar_delay(0), .r_delay(0), .rresp(2'b00)); endtask
endclass

class InstructionFetchUnit_dir_early_rvalid_seq extends InstructionFetchUnit_base_seq; // TC_DIR_14
  // Closes cond coverage gaps at lines 95/134: asserts rvalid one cycle early
  // so it overlaps the ADDR->WAIT_R transition, hitting rvalid=1,rready=0.
  `uvm_object_utils(InstructionFetchUnit_dir_early_rvalid_seq)
  function new(string name = "InstructionFetchUnit_dir_early_rvalid_seq"); super.new(name); endfunction
  task body(); send_fetch(.pc(32'h0000_9000), .ar_delay(1), .r_delay(0), .rresp(2'b00), .early_rvalid(1)); endtask
endclass

//=========================================================================
// TC_DIR_15 - closes cg05_handshake_latency cross bin
// [ar_lat=long_l(>=4)] x [r_lat=short_l(1-3)].
//
// ADDED (this revision): c_delays_default only softly constrains ar_delay
// and r_delay to independent uniform [0:10] ranges, so the joint region
// where AR latency is long (>=4) AND R latency is short (1-3) is
// statistically under-sampled by pure random runs and was left uncovered.
// This sequence forces that exact combination directly.
//=========================================================================
class InstructionFetchUnit_dir_ar_long_r_short_latency_seq extends InstructionFetchUnit_base_seq; // TC_DIR_15
  `uvm_object_utils(InstructionFetchUnit_dir_ar_long_r_short_latency_seq)
  function new(string name = "InstructionFetchUnit_dir_ar_long_r_short_latency_seq"); super.new(name); endfunction
  task body();
    send_fetch(.pc(32'h0000_9100), .ar_delay(6), .r_delay(2), .rresp(2'b00));
  endtask
endclass

//=========================================================================
// 5.6 Error / Illegal Input
//=========================================================================
class InstructionFetchUnit_ill_rresp_exokay_seq extends InstructionFetchUnit_base_seq; // TC_ILL_01
  `uvm_object_utils(InstructionFetchUnit_ill_rresp_exokay_seq)
  function new(string name = "InstructionFetchUnit_ill_rresp_exokay_seq"); super.new(name); endfunction
  task body(); send_fetch(.pc(32'h0000_8000), .ar_delay(1), .r_delay(1), .rresp(2'b01)); endtask
endclass

class InstructionFetchUnit_ill_forced_illegal_fsm_state_seq extends InstructionFetchUnit_base_seq; // TC_ILL_02
  `uvm_object_utils(InstructionFetchUnit_ill_forced_illegal_fsm_state_seq)
  function new(string name = "InstructionFetchUnit_ill_forced_illegal_fsm_state_seq"); super.new(name); endfunction
  task body();
    send_force_illegal_state();
    send_force_illegal_state();
    send_fetch(.pc(32'h0000_8004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_ill_arvalid_never_acked_seq extends InstructionFetchUnit_base_seq; // TC_ILL_03
  `uvm_object_utils(InstructionFetchUnit_ill_arvalid_never_acked_seq)
  function new(string name = "InstructionFetchUnit_ill_arvalid_never_acked_seq"); super.new(name); endfunction
  task body();
    send_unresponsive_bus(.pc(32'h0000_8008), .watchdog(200));
  endtask
endclass

//=========================================================================
// 5.7 Stress / Back-to-Back
//=========================================================================
class InstructionFetchUnit_stress_continuous_min_latency_fetch_seq extends InstructionFetchUnit_base_seq; // TC_STR_01
  `uvm_object_utils(InstructionFetchUnit_stress_continuous_min_latency_fetch_seq)
  rand int unsigned num_xfers = 10000;
  function new(string name = "InstructionFetchUnit_stress_continuous_min_latency_fetch_seq"); super.new(name); endfunction
  task body();
    bit [31:0] pc = 32'h0001_0000;
    repeat (num_xfers) begin
      send_fetch(.pc(pc), .ar_delay(0), .r_delay(0), .rresp(2'b00));
      pc += 4;
    end
  endtask
endclass

class InstructionFetchUnit_stress_continuous_flush_toggle_seq extends InstructionFetchUnit_base_seq; // TC_STR_02
  `uvm_object_utils(InstructionFetchUnit_stress_continuous_flush_toggle_seq)
  rand int unsigned num_cycles = 10000;
  function new(string name = "InstructionFetchUnit_stress_continuous_flush_toggle_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    fork
      begin // background continuous fetches
        forever send_fetch(.pc($urandom()), .ar_delay($urandom_range(0,3)), .r_delay($urandom_range(0,3)), .rresp(2'b00));
      end
      begin // foreground flush toggling every cycle
        repeat (num_cycles) begin
          item = InstructionFetchUnit_seq_item::type_id::create("item");
          start_item(item);
          if (!item.randomize() with { ctrl_only == 1; flush_assert dist {0:=50,1:=50};
                                        force_illegal_state == 0; inject_async_reset == 0;
                                        hold_arready_low == 0; })
            `uvm_error("RANDFAIL", "continuous_flush_toggle randomize failed")
          finish_item(item);
        end
      end
    join_any
    disable fork;
  endtask
endclass

class InstructionFetchUnit_stress_max_rate_errors_and_flushes_seq extends InstructionFetchUnit_base_seq; // TC_STR_03
  `uvm_object_utils(InstructionFetchUnit_stress_max_rate_errors_and_flushes_seq)
  rand int unsigned num_xfers = 5000;
  function new(string name = "InstructionFetchUnit_stress_max_rate_errors_and_flushes_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_seq_item item;
    repeat (num_xfers) begin
      item = InstructionFetchUnit_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize() with {
            ctrl_only == 0; force_illegal_state == 0; inject_async_reset == 0; hold_arready_low == 0;
            ar_delay inside {[0:2]};
            r_delay  inside {[0:2]};
            rresp dist { 2'b00 := 40, 2'b01 := 20, 2'b10 := 20, 2'b11 := 20 };
            flush_assert dist { 0 := 50, 1 := 50 };
            flush_offset inside {[0:3]};
          })
        `uvm_error("RANDFAIL", "max_rate_errors_and_flushes randomize failed")
      finish_item(item);
    end
  endtask
endclass

//=========================================================================
// TC_ILL_04 - exercises cur_state==ILLEGAL crosses in cg04 (pc bins) and
// cg01 (flush=0 side, since flush=1 side is now excluded via ignore_bins
// in the coverage model - see InstructionFetchUnit_coverage.sv).
//
// FIXED (this revision): the previous version used send_force_illegal_state
// for every step, including the pc-bin sweep. That backdoors dut.state
// directly via force/release in tb_top and never touches axi_rresp, so it
// can never produce instruction_access_fault=1 - and the coverage model
// only sets cur_state=ILLEGAL on instruction_access_fault (see write() in
// InstructionFetchUnit_coverage.sv). Those steps were no-ops for cg04.
// cur_state==ILLEGAL in the *coverage model's* sense requires a real
// errored (rresp!=OKAY), non-flushed fetch at the target PC.
//
// This also covers the cg04 [pc=max] x [state=illegal] cross bin via the
// rresp=DECERR fetch at pc=32'hFFFF_FFFF below.
//=========================================================================
class InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq extends InstructionFetchUnit_base_seq; // TC_ILL_04
  `uvm_object_utils(InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq)
  function new(string name = "InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq"); super.new(name); endfunction
  task body();
	   `uvm_info("TC_ILL_04_START", "TC_ILL_04 sequence body entered", UVM_LOW)
    // illegal (cg04 sense) x zero
    send_fetch(.pc(32'h0000_0000), .ar_delay(0), .r_delay(0), .rresp(2'b10));
    // illegal x word_unaligned
    send_fetch(.pc(32'h0000_A003), .ar_delay(0), .r_delay(0), .rresp(2'b01));

    // illegal x max.
    //
    // FIXED (this revision): cg04's cur_state is sampled directly from
    // t.dut_state (the DUT's literal FSM register), NOT inferred from
    // instruction_access_fault. A bad AXI response (rresp!=OKAY) never
    // drives dut.state to 2'b11 - only the force_illegal_state watcher
    // does that. The previous send_fetch(pc=max, rresp=DECERR) below was
    // therefore a no-op for this cross bin; it could only ever hit
    // cp_pc=max x cp_state=wait_r/addr/idle, never =illegal.
    //
    // Also, send_force_illegal_state() drives pc_current itself via its
    // own ctrl_only-style write, which happens AFTER the force/release
    // window on the same item - so pc_current and the illegal state never
    // actually overlap on the same sampled cycle if pc is only set there.
    // Pre-loading pc_current=0xFFFF_FFFF on a separate item first ensures
    // it is still latched (nothing else drives pc_current in between)
    // during the cycle dut.state is forced to 2'b11.
    send_ctrl_only(.pc(32'hFFFF_FFFF));
    send_force_illegal_state(.pc(32'hFFFF_FFFF));
    
    // Closes cg04's remaining cross bin: cp_pc=word_unaligned x cp_state=illegal.
    // Mirrors the max-pc pattern above: pre-load pc_current on a separate
    // ctrl_only item first, since send_force_illegal_state() itself writes
    // pc_current AFTER the force/release window closes on that same item.
    send_ctrl_only(.pc(32'h0000_A007));
    send_force_illegal_state(.pc(32'h0000_A007));
    
    send_ctrl_only(.pc(32'h0000_0000));
    send_force_illegal_state(.pc(32'h0000_0000));       // [pc=zero, state=illegal]

    send_ctrl_only(.pc(32'h0000_A008));                  // word-aligned, nonzero, non-max
    send_force_illegal_state(.pc(32'h0000_A008));        // [pc=word_aligned, state=illegal]
    // Retain the original RTL-recovery check (state=2'b11 force/release,
    // F12) as a separate, legitimate step - this is a different concern
    // (FSM recovery) from the cg04 pc-bin sweep above.
    send_force_illegal_state(.pc(32'h0000_A300), .flush_assert(0));
    send_fetch(.pc(32'h0000_A010), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

//=========================================================================
// Regression: runs the full directed + corner + illegal suite back to back
//=========================================================================
class InstructionFetchUnit_full_directed_regression_seq extends InstructionFetchUnit_base_seq;
  `uvm_object_utils(InstructionFetchUnit_full_directed_regression_seq)
  function new(string name = "InstructionFetchUnit_full_directed_regression_seq"); super.new(name); endfunction
  task body();
    InstructionFetchUnit_sanity_basic_fetch_seq                          s00 = InstructionFetchUnit_sanity_basic_fetch_seq::type_id::create("s00");
    InstructionFetchUnit_dir_basic_okay_seq                              s01 = InstructionFetchUnit_dir_basic_okay_seq::type_id::create("s01");
    InstructionFetchUnit_dir_axi_error_slverr_seq                        s02 = InstructionFetchUnit_dir_axi_error_slverr_seq::type_id::create("s02");
    InstructionFetchUnit_dir_axi_error_decerr_seq                        s03 = InstructionFetchUnit_dir_axi_error_decerr_seq::type_id::create("s03");
    InstructionFetchUnit_dir_flush_in_addr_seq                           s04 = InstructionFetchUnit_dir_flush_in_addr_seq::type_id::create("s04");
    InstructionFetchUnit_dir_flush_in_wait_r_seq                         s05 = InstructionFetchUnit_dir_flush_in_wait_r_seq::type_id::create("s05");
    InstructionFetchUnit_dir_flush_pending_multi_cycle_seq               s06 = InstructionFetchUnit_dir_flush_pending_multi_cycle_seq::type_id::create("s06");
    InstructionFetchUnit_dir_back_to_back_fetch_seq                      s07 = InstructionFetchUnit_dir_back_to_back_fetch_seq::type_id::create("s07");
    InstructionFetchUnit_dir_stall_across_states_seq                     s08 = InstructionFetchUnit_dir_stall_across_states_seq::type_id::create("s08");
    InstructionFetchUnit_dir_async_reset_midtransaction_seq              s09 = InstructionFetchUnit_dir_async_reset_midtransaction_seq::type_id::create("s09");
    InstructionFetchUnit_dir_illegal_state_recovery_seq                  s10 = InstructionFetchUnit_dir_illegal_state_recovery_seq::type_id::create("s10");
    InstructionFetchUnit_dir_pc_change_midtransaction_seq                s11 = InstructionFetchUnit_dir_pc_change_midtransaction_seq::type_id::create("s11");
    InstructionFetchUnit_dir_early_rvalid_seq                            s12 = InstructionFetchUnit_dir_early_rvalid_seq::type_id::create("s12");
    InstructionFetchUnit_dir_ar_long_r_short_latency_seq                 s13 = InstructionFetchUnit_dir_ar_long_r_short_latency_seq::type_id::create("s13");
    InstructionFetchUnit_dir_async_reset_in_addr_seq                     s14 = InstructionFetchUnit_dir_async_reset_in_addr_seq::type_id::create("s14");
    InstructionFetchUnit_dir_pc_addr_bit_toggle_sweep_seq                 s15 = InstructionFetchUnit_dir_pc_addr_bit_toggle_sweep_seq::type_id::create("s15");
    InstructionFetchUnit_corn_pc_all_zero_seq                            c01 = InstructionFetchUnit_corn_pc_all_zero_seq::type_id::create("c01");
    InstructionFetchUnit_corn_pc_all_ones_seq                            c02 = InstructionFetchUnit_corn_pc_all_ones_seq::type_id::create("c02");
    InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq       c03 = InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq::type_id::create("c03");
    InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq        c04 = InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq::type_id::create("c04");
    InstructionFetchUnit_corn_back_to_back_flushes_seq                   c05 = InstructionFetchUnit_corn_back_to_back_flushes_seq::type_id::create("c05");
    InstructionFetchUnit_corn_zero_wait_handshakes_seq                   c06 = InstructionFetchUnit_corn_zero_wait_handshakes_seq::type_id::create("c06");
    InstructionFetchUnit_ill_rresp_exokay_seq                            i01 = InstructionFetchUnit_ill_rresp_exokay_seq::type_id::create("i01");
    InstructionFetchUnit_ill_forced_illegal_fsm_state_seq                i02 = InstructionFetchUnit_ill_forced_illegal_fsm_state_seq::type_id::create("i02");
    InstructionFetchUnit_ill_arvalid_never_acked_seq                     i03 = InstructionFetchUnit_ill_arvalid_never_acked_seq::type_id::create("i03");
    InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq            i04 = InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq::type_id::create("i04");

    s00.start(m_sequencer); s01.start(m_sequencer); s02.start(m_sequencer); s03.start(m_sequencer);
    s04.start(m_sequencer); s05.start(m_sequencer); s06.start(m_sequencer); s07.start(m_sequencer);
    s08.start(m_sequencer); s09.start(m_sequencer); s10.start(m_sequencer); s11.start(m_sequencer);
    s12.start(m_sequencer); s13.start(m_sequencer); s14.start(m_sequencer); s15.start(m_sequencer);
    c01.start(m_sequencer); c02.start(m_sequencer); c03.start(m_sequencer); c04.start(m_sequencer);
    c05.start(m_sequencer); c06.start(m_sequencer);
    i01.start(m_sequencer); i02.start(m_sequencer); i03.start(m_sequencer); i04.start(m_sequencer);
  endtask
endclass

`endif
