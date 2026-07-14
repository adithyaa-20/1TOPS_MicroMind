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

class InstructionFetchUnit_dir_flush_in_addr_seq extends InstructionFetchUnit_base_seq; // TC_DIR_04 (F06)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_in_addr_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_in_addr_seq"); super.new(name); endfunction
  task body();
    // flush pulses before arready (ar_delay=3, flush at offset 1 -> lands in ADDR)
    send_fetch(.pc(32'h0000_3000), .ar_delay(3), .r_delay(2), .rresp(2'b00),
               .flush_assert(1), .flush_offset(1));
    send_fetch(.pc(32'h0000_3004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_flush_in_wait_r_seq extends InstructionFetchUnit_base_seq; // TC_DIR_05 (F07)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_in_wait_r_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_in_wait_r_seq"); super.new(name); endfunction
  task body();
    // ar_delay=1 (AR handshake at cyc1), flush at offset 3 -> after AR done, in WAIT_R, before rvalid (r_delay=4)
    send_fetch(.pc(32'h0000_3008), .ar_delay(1), .r_delay(4), .rresp(2'b00),
               .flush_assert(1), .flush_offset(3));
    send_fetch(.pc(32'h0000_300C), .ar_delay(0), .r_delay(0), .rresp(2'b00));
  endtask
endclass

class InstructionFetchUnit_dir_flush_pending_multi_cycle_seq extends InstructionFetchUnit_base_seq; // TC_DIR_06 (F08)
  `uvm_object_utils(InstructionFetchUnit_dir_flush_pending_multi_cycle_seq)
  function new(string name = "InstructionFetchUnit_dir_flush_pending_multi_cycle_seq"); super.new(name); endfunction
  task body();
    // flush once early in WAIT_R, then long r_delay to hold flush_pending across many wait cycles
    send_fetch(.pc(32'h0000_3010), .ar_delay(0), .r_delay(8), .rresp(2'b00),
               .flush_assert(1), .flush_offset(1));
    send_fetch(.pc(32'h0000_3014), .ar_delay(0), .r_delay(0), .rresp(2'b00));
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
// New: exercises illegal state across the PC bins/flush that were dead
// (cg01 cx_state_flush illegal x flush=1; cg04 cx_pc_state illegal x
// max/word_aligned/word_unaligned/mid_range). TC_ILL_04.
//=========================================================================
class InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq extends InstructionFetchUnit_base_seq; // TC_ILL_04
  `uvm_object_utils(InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq)
  function new(string name = "InstructionFetchUnit_ill_illegal_state_pc_flush_sweep_seq"); super.new(name); endfunction
  task body();
    // illegal x max
    send_force_illegal_state(.pc(32'hFFFF_FFFF), .flush_assert(0));
    send_fetch(.pc(32'h0000_A000), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    // illegal x word_aligned (non-zero, non-max, bottom 2 bits == 00)
    send_force_illegal_state(.pc(32'h0000_A100), .flush_assert(0));
    send_fetch(.pc(32'h0000_A004), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    // illegal x word_unaligned
    send_force_illegal_state(.pc(32'h0000_A103), .flush_assert(0));
    send_fetch(.pc(32'h0000_A008), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    // illegal x mid_range (falls to default bin - use something not caught by
    // zero/max/word_aligned/word_unaligned per cg04's `with` predicates)
    send_force_illegal_state(.pc(32'h0000_A200), .flush_assert(0));
    send_fetch(.pc(32'h0000_A00C), .ar_delay(0), .r_delay(0), .rresp(2'b00));
    // illegal x flush=1 (closes cg01 cx_state_flush illegal/flush bin)
    send_force_illegal_state(.pc(32'h0000_A300), .flush_assert(1));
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
    s12.start(m_sequencer);
    c01.start(m_sequencer); c02.start(m_sequencer); c03.start(m_sequencer); c04.start(m_sequencer);
    c05.start(m_sequencer); c06.start(m_sequencer);
    i01.start(m_sequencer); i02.start(m_sequencer); i03.start(m_sequencer); i04.start(m_sequencer);
  endtask
endclass

`endif
