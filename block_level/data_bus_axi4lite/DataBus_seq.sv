//=============================================================
// DataBus_seq.sv
// One sequence class per test-plan test case (Section 5).
// DataBus_base_seq provides shared helper tasks so each
// individual sequence body stays a short, readable description
// of that test case's stimulus.
//=============================================================

`ifndef DATABUS_SEQ_SV
`define DATABUS_SEQ_SV

//-------------------------------------------------------------
// Base sequence: common item-issue helpers
//-------------------------------------------------------------
class DataBus_base_seq extends uvm_sequence #(DataBus_seq_item);

    `uvm_object_utils(DataBus_base_seq)

    function new(string name = "DataBus_base_seq");
        super.new(name);
    endfunction

    task issue_idle();
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with { op_type == OP_NONE; })
            `uvm_error("SEQ", "randomize failed: idle")
        finish_item(it);
    endtask

    task issue_load(bit [2:0] funct3, bit [31:0] addr,
                     bit [1:0] rresp = 2'b00, bit [31:0] rdata = 32'h0,
                     int unsigned ar_lat = 0, int unsigned r_lat = 0,
                     bit never_ack = 1'b0);
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type       == OP_READ;
            funct3        == local::funct3;
            alu_result    == local::addr;
            axi_rresp     == local::rresp;
            axi_rdata     == local::rdata;
            ar_latency    == local::ar_lat;
            r_latency     == local::r_lat;
            never_ack_ar  == local::never_ack;
        }) `uvm_error("SEQ", "randomize failed: load")
        finish_item(it);
    endtask

    task issue_store(bit [2:0] funct3, bit [31:0] addr, bit [31:0] data,
                      bit [1:0] bresp = 2'b00,
                      int unsigned aw_lat = 0, int unsigned w_lat = 0, int unsigned b_lat = 0,
                      bit never_ack_w = 1'b0);
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type      == OP_WRITE;
            funct3       == local::funct3;
            alu_result   == local::addr;
            rd2          == local::data;
            axi_bresp    == local::bresp;
            aw_latency   == local::aw_lat;
            w_latency    == local::w_lat;
            b_latency    == local::b_lat;
            never_ack_w  == local::never_ack_w;
        }) `uvm_error("SEQ", "randomize failed: store")
        finish_item(it);
    endtask

    task issue_both(bit [2:0] funct3, bit [31:0] addr);
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type    == OP_BOTH;
            funct3     == local::funct3;
            alu_result == local::addr;
        }) `uvm_error("SEQ", "randomize failed: both")
        finish_item(it);
    endtask

    task issue_reset(int unsigned cycles);
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type             == OP_ASYNC_RESET;
            reset_assert_cycles == local::cycles;
        }) `uvm_error("SEQ", "randomize failed: reset")
        finish_item(it);
    endtask

    task issue_force_state(bit [2:0] val, int unsigned cycles);
        DataBus_seq_item it;
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type            == OP_FORCE_STATE;
            force_state_value  == local::val;
            force_state_cycles == local::cycles;
        }) `uvm_error("SEQ", "randomize failed: force_state")
        finish_item(it);
    endtask

endclass

//=============================================================
// 5.1 Sanity
//=============================================================
class DataBus_sanity_seq extends DataBus_base_seq;
    `uvm_object_utils(DataBus_sanity_seq)
    function new(string name = "DataBus_sanity_seq"); super.new(name); endfunction
    task body();
        issue_load(3'b010, 32'h0000_1000, 2'b00, 32'hDEAD_BEEF);   // aligned word load, OKAY
        issue_store(3'b010, 32'h0000_2000, 32'hCAFE_F00D, 2'b00);  // aligned word store, OKAY
    endtask
endclass

//=============================================================
// 5.2 Directed
//=============================================================
class DataBus_dir_word_load_okay_seq extends DataBus_base_seq; // TC_DIR_01
    `uvm_object_utils(DataBus_dir_word_load_okay_seq)
    function new(string name = "DataBus_dir_word_load_okay_seq"); super.new(name); endfunction
    task body(); issue_load(3'b010, 32'h0000_0100, 2'b00, 32'h1234_5678); endtask
endclass

class DataBus_dir_byte_load_signed_seq extends DataBus_base_seq; // TC_DIR_02
    `uvm_object_utils(DataBus_dir_byte_load_signed_seq)
    function new(string name = "DataBus_dir_byte_load_signed_seq"); super.new(name); endfunction
    task body();
        for (int lane = 0; lane < 4; lane++)
            issue_load(3'b000, 32'h0000_1000 + lane, 2'b00, 32'h81_7F_02_FF);
    endtask
endclass

class DataBus_dir_byte_load_unsigned_seq extends DataBus_base_seq; // TC_DIR_03
    `uvm_object_utils(DataBus_dir_byte_load_unsigned_seq)
    function new(string name = "DataBus_dir_byte_load_unsigned_seq"); super.new(name); endfunction
    task body();
        for (int lane = 0; lane < 4; lane++)
            issue_load(3'b100, 32'h0000_1000 + lane, 2'b00, 32'h81_7F_02_FF);
    endtask
endclass

class DataBus_dir_half_load_sign_unsigned_seq extends DataBus_base_seq; // TC_DIR_04
    `uvm_object_utils(DataBus_dir_half_load_sign_unsigned_seq)
    function new(string name = "DataBus_dir_half_load_sign_unsigned_seq"); super.new(name); endfunction
    task body();
        issue_load(3'b001, 32'h0000_0200, 2'b00, 32'h8001_7FFE); // LH, low half
        issue_load(3'b001, 32'h0000_0202, 2'b00, 32'h8001_7FFE); // LH, high half
        issue_load(3'b101, 32'h0000_0200, 2'b00, 32'h8001_7FFE); // LHU, low half
        issue_load(3'b101, 32'h0000_0202, 2'b00, 32'h8001_7FFE); // LHU, high half
    endtask
endclass

class DataBus_dir_read_error_slverr_seq extends DataBus_base_seq; // TC_DIR_05
    `uvm_object_utils(DataBus_dir_read_error_slverr_seq)
    function new(string name = "DataBus_dir_read_error_slverr_seq"); super.new(name); endfunction
    task body(); issue_load(3'b010, 32'h0000_0300, 2'b10, 32'hFFFF_FFFF); endtask // SLVERR
endclass

class DataBus_dir_byte_store_all_lanes_seq extends DataBus_base_seq; // TC_DIR_06
    `uvm_object_utils(DataBus_dir_byte_store_all_lanes_seq)
    function new(string name = "DataBus_dir_byte_store_all_lanes_seq"); super.new(name); endfunction
    task body();
        for (int lane = 0; lane < 4; lane++)
            issue_store(3'b000, 32'h0000_4000 + lane, 32'h0000_00AB);
    endtask
endclass

class DataBus_dir_half_store_both_lanes_seq extends DataBus_base_seq; // TC_DIR_07
    `uvm_object_utils(DataBus_dir_half_store_both_lanes_seq)
    function new(string name = "DataBus_dir_half_store_both_lanes_seq"); super.new(name); endfunction
    task body();
        issue_store(3'b001, 32'h0000_0500, 32'h0000_ABCD); // low half
        issue_store(3'b001, 32'h0000_0502, 32'h0000_ABCD); // high half
    endtask
endclass

class DataBus_dir_word_store_seq extends DataBus_base_seq; // TC_DIR_08
    `uvm_object_utils(DataBus_dir_word_store_seq)
    function new(string name = "DataBus_dir_word_store_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_0600, 32'h1122_3344); endtask
endclass

class DataBus_dir_aw_before_w_seq extends DataBus_base_seq; // TC_DIR_09
    `uvm_object_utils(DataBus_dir_aw_before_w_seq)
    function new(string name = "DataBus_dir_aw_before_w_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_0700, 32'hA5A5_A5A5, 2'b00, 0, 4, 0); endtask // AW ready immediately, W delayed
endclass

class DataBus_dir_w_before_aw_seq extends DataBus_base_seq; // TC_DIR_10
    `uvm_object_utils(DataBus_dir_w_before_aw_seq)
    function new(string name = "DataBus_dir_w_before_aw_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_0800, 32'h5A5A_5A5A, 2'b00, 4, 0, 0); endtask // W ready immediately, AW delayed
endclass

class DataBus_dir_write_error_decerr_seq extends DataBus_base_seq; // TC_DIR_11
    `uvm_object_utils(DataBus_dir_write_error_decerr_seq)
    function new(string name = "DataBus_dir_write_error_decerr_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_0900, 32'hFEED_FACE, 2'b11); endtask // DECERR
endclass

class DataBus_dir_misaligned_half_load_seq extends DataBus_base_seq; // TC_DIR_12
    `uvm_object_utils(DataBus_dir_misaligned_half_load_seq)
    function new(string name = "DataBus_dir_misaligned_half_load_seq"); super.new(name); endfunction
    task body(); issue_load(3'b001, 32'h0000_0A01); endtask // odd address
endclass

class DataBus_dir_misaligned_word_store_seq extends DataBus_base_seq; // TC_DIR_13
    `uvm_object_utils(DataBus_dir_misaligned_word_store_seq)
    function new(string name = "DataBus_dir_misaligned_word_store_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_0B02, 32'h0000_0001); endtask // not 4-byte aligned
endclass

class DataBus_dir_simultaneous_rw_seq extends DataBus_base_seq; // TC_DIR_14
    `uvm_object_utils(DataBus_dir_simultaneous_rw_seq)
    function new(string name = "DataBus_dir_simultaneous_rw_seq"); super.new(name); endfunction
    task body(); issue_both(3'b010, 32'h0000_0C00); endtask
endclass

class DataBus_dir_stall_across_states_seq extends DataBus_base_seq; // TC_DIR_15
    `uvm_object_utils(DataBus_dir_stall_across_states_seq)
    function new(string name = "DataBus_dir_stall_across_states_seq"); super.new(name); endfunction
    task body();
        issue_load(3'b010, 32'h0000_0D00, 2'b00, 32'h0000_0001, 3, 3);   // visible wait cycles
        issue_store(3'b010, 32'h0000_0D04, 32'h0000_0002, 2'b00, 2, 2, 2);
    endtask
endclass

class DataBus_dir_async_reset_midtxn_seq extends DataBus_base_seq; // TC_DIR_16
    `uvm_object_utils(DataBus_dir_async_reset_midtxn_seq)
    function new(string name = "DataBus_dir_async_reset_midtxn_seq"); super.new(name); endfunction
    task body();
        // Long AXI latency so the reset lands mid-READ_DATA-wait
        fork
            issue_load(3'b010, 32'h0000_0E00, 2'b00, 32'h0, 2, 8);
        join_none
        #25 issue_reset(2); // async pulse partway through the read
        issue_idle();

        // Same for a write, reset lands mid-WRITE_REQ
        fork
            issue_store(3'b010, 32'h0000_0E04, 32'hABCD_1234, 2'b00, 2, 8, 2);
        join_none
        #25 issue_reset(2);
        issue_idle();
    endtask
endclass

class DataBus_dir_illegal_state_recovery_seq extends DataBus_base_seq; // TC_DIR_17
    `uvm_object_utils(DataBus_dir_illegal_state_recovery_seq)
    function new(string name = "DataBus_dir_illegal_state_recovery_seq"); super.new(name); endfunction
    task body();
        issue_force_state(3'd6, 1);
        issue_idle();
    endtask
endclass

//=============================================================
// 5.3 Random
//=============================================================
class DataBus_rand_req_axi_timing_seq extends DataBus_base_seq; // TC_RAND_01
    `uvm_object_utils(DataBus_rand_req_axi_timing_seq)
    function new(string name = "DataBus_rand_req_axi_timing_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;
        repeat (500) begin
            it = DataBus_seq_item::type_id::create("it");
            start_item(it);
            if (!it.randomize() with {
                op_type inside {OP_READ, OP_WRITE};
            }) `uvm_error("SEQ", "randomize failed: rand_req_axi_timing")
            finish_item(it);
        end
    endtask
endclass

class DataBus_rand_toggle_all_inputs_seq extends DataBus_base_seq; // TC_RAND_02
    `uvm_object_utils(DataBus_rand_toggle_all_inputs_seq)
    function new(string name = "DataBus_rand_toggle_all_inputs_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;
        repeat (2000) begin
            it = DataBus_seq_item::type_id::create("it");
            start_item(it);
            if (!it.randomize() with {
                op_type == OP_RAW_TOGGLE;
                // Fully unconstrained funct3 here on purpose, including the
                // otherwise-illegal 3'b011 encoding.
            }) `uvm_error("SEQ", "randomize failed: rand_toggle_all_inputs")
            finish_item(it);
        end
	issue_reset(2);
    endtask
endclass

//=============================================================
// 5.4 Constrained Random
//=============================================================
class DataBus_crand_size_align_seq extends DataBus_base_seq; // TC_CRAND_01
    `uvm_object_utils(DataBus_crand_size_align_seq)
    function new(string name = "DataBus_crand_size_align_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;
        repeat (300) begin
            it = DataBus_seq_item::type_id::create("it");
            start_item(it);
            if (!it.randomize() with {
                op_type inside {OP_READ, OP_WRITE};
                funct3[1:0] dist {2'b10 := 50, 2'b01 := 30, 2'b00 := 20};
                // 80% aligned / 20% misaligned for whichever size was picked
                (funct3[1:0] == 2'b10) -> (alu_result[1:0] dist {2'b00 := 80, 2'b01 := 7, 2'b10 := 6, 2'b11 := 7});
                (funct3[1:0] == 2'b01) -> (alu_result[0]   dist {1'b0 := 80, 1'b1 := 20});
                (funct3[1:0] == 2'b00) -> (alu_result[1:0] inside {[0:3]}); // byte always "aligned"
            }) `uvm_error("SEQ", "randomize failed: crand_size_align")
            finish_item(it);
        end
    endtask
endclass

class DataBus_crand_resp_latency_seq extends DataBus_base_seq; // TC_CRAND_02
    `uvm_object_utils(DataBus_crand_resp_latency_seq)
    function new(string name = "DataBus_crand_resp_latency_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;
        repeat (300) begin
            it = DataBus_seq_item::type_id::create("it");
            start_item(it);
            if (!it.randomize() with {
                op_type inside {OP_READ, OP_WRITE};
                axi_rresp dist {2'b00 := 90, 2'b01 := 4, 2'b10 := 3, 2'b11 := 3};
                axi_bresp dist {2'b00 := 90, 2'b01 := 4, 2'b10 := 3, 2'b11 := 3};
                ar_latency inside {[0:10]};
                r_latency  inside {[0:10]};
                aw_latency inside {[0:10]};
                w_latency  inside {[0:10]};
                b_latency  inside {[0:10]};
            }) `uvm_error("SEQ", "randomize failed: crand_resp_latency")
            finish_item(it);
        end
    endtask
endclass

//=============================================================
// 5.5 Corner Cases
//=============================================================
class DataBus_corn_addr_all_zero_seq extends DataBus_base_seq; // TC_CORN_01
    `uvm_object_utils(DataBus_corn_addr_all_zero_seq)
    function new(string name = "DataBus_corn_addr_all_zero_seq"); super.new(name); endfunction
    task body(); issue_load(3'b010, 32'h0000_0000, 2'b00, 32'hA5A5_A5A5); endtask
endclass

class DataBus_corn_addr_max_seq extends DataBus_base_seq; // TC_CORN_02
    `uvm_object_utils(DataBus_corn_addr_max_seq)
    function new(string name = "DataBus_corn_addr_max_seq"); super.new(name); endfunction
    task body(); issue_load(3'b010, 32'hFFFF_FFFC, 2'b00, 32'h5A5A_5A5A); endtask
endclass

class DataBus_corn_half_addr_boundary_seq extends DataBus_base_seq; // TC_CORN_03
    `uvm_object_utils(DataBus_corn_half_addr_boundary_seq)
    function new(string name = "DataBus_corn_half_addr_boundary_seq"); super.new(name); endfunction
    task body();
        repeat (4) begin
            issue_load(3'b001, 32'h0000_1000); // aligned
            issue_load(3'b001, 32'h0000_1001); // misaligned
        end
    endtask
endclass

class DataBus_corn_word_addr_all_offsets_seq extends DataBus_base_seq; // TC_CORN_04
    `uvm_object_utils(DataBus_corn_word_addr_all_offsets_seq)
    function new(string name = "DataBus_corn_word_addr_all_offsets_seq"); super.new(name); endfunction
    task body();
        for (int off = 0; off < 4; off++)
            issue_load(3'b010, 32'h0000_2000 + off);
    endtask
endclass

class DataBus_corn_aw_w_same_cycle_seq extends DataBus_base_seq; // TC_CORN_05
    `uvm_object_utils(DataBus_corn_aw_w_same_cycle_seq)
    function new(string name = "DataBus_corn_aw_w_same_cycle_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_1300, 32'h1357_9BDF, 2'b00, 0, 0, 0); endtask
endclass

class DataBus_corn_zero_wait_all_channels_seq extends DataBus_base_seq; // TC_CORN_06
    `uvm_object_utils(DataBus_corn_zero_wait_all_channels_seq)
    function new(string name = "DataBus_corn_zero_wait_all_channels_seq"); super.new(name); endfunction
    task body();
        issue_load(3'b010, 32'h0000_1400, 2'b00, 32'h0F0F_0F0F, 0, 0);
        issue_store(3'b010, 32'h0000_1404, 32'hF0F0_F0F0, 2'b00, 0, 0, 0);
    endtask
endclass

class DataBus_corn_back_to_back_load_store_seq extends DataBus_base_seq; // TC_CORN_07
    `uvm_object_utils(DataBus_corn_back_to_back_load_store_seq)
    function new(string name = "DataBus_corn_back_to_back_load_store_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 20; i++) begin
            if (i[0]) issue_store(3'b010, 32'h0000_1500 + (i*4), i);
            else      issue_load(3'b010, 32'h0000_1500 + (i*4));
        end
    endtask
endclass

//=============================================================
// 5.6 Error / Illegal Input
//=============================================================
class DataBus_ill_rresp_exokay_seq extends DataBus_base_seq; // TC_ILL_01
    `uvm_object_utils(DataBus_ill_rresp_exokay_seq)
    function new(string name = "DataBus_ill_rresp_exokay_seq"); super.new(name); endfunction
    task body(); issue_load(3'b010, 32'h0000_1600, 2'b01, 32'h1111_1111); endtask // EXOKAY
endclass

class DataBus_ill_bresp_exokay_seq extends DataBus_base_seq; // TC_ILL_02
    `uvm_object_utils(DataBus_ill_bresp_exokay_seq)
    function new(string name = "DataBus_ill_bresp_exokay_seq"); super.new(name); endfunction
    task body(); issue_store(3'b010, 32'h0000_1700, 32'h2222_2222, 2'b01); endtask // EXOKAY
endclass

class DataBus_ill_forced_illegal_fsm_seq extends DataBus_base_seq; // TC_ILL_03
    `uvm_object_utils(DataBus_ill_forced_illegal_fsm_seq)
    function new(string name = "DataBus_ill_forced_illegal_fsm_seq"); super.new(name); endfunction
    task body();
        issue_force_state(3'd6, 1);
        issue_idle();
        issue_force_state(3'd7, 1);
        issue_force_state(3'd0, 1); // revert to close force_state_val toggle 1->0
        issue_idle();
    endtask
endclass

class DataBus_ill_arvalid_never_acked_seq extends DataBus_base_seq; // TC_ILL_04
    `uvm_object_utils(DataBus_ill_arvalid_never_acked_seq)
    function new(string name = "DataBus_ill_arvalid_never_acked_seq"); super.new(name); endfunction
    task body();
        issue_load(3'b010, 32'h0000_1800, 2'b00, 32'h0, 0, 0, 1'b1); // never_ack_ar
        // hold the sequencer idle so the test-level watchdog can
        // observe the stall without any further transactions issued
        repeat (50) issue_idle();
        // The never_ack_ar item above leaves axi_arvalid asserted and the
        // DUT's FSM permanently parked in READ_ADDR (stall_d never clears),
        // since real DUT/AXI logic has no timeout of its own. Without this
        // reset, every subsequent test in the regression would block
        // forever in the driver's "wait for stall_d to clear" loop before
        // it can even issue its first item -- this is what was causing
        // PH_TIMEOUT. Reset restores the DUT to a known IDLE state before
        // control returns to the next test.
        issue_reset(2);
    endtask
endclass

class DataBus_ill_w_never_acked_seq extends DataBus_base_seq; // TC_ILL_05
    `uvm_object_utils(DataBus_ill_w_never_acked_seq)
    function new(string name = "DataBus_ill_w_never_acked_seq"); super.new(name); endfunction
    task body();
        issue_store(3'b010, 32'h0000_1900, 32'h3333_3333, 2'b00, 0, 0, 0, 1'b1); // never_ack_w, AW completes normally
        repeat (50) issue_idle();
        // Same wedge/reset rationale as DataBus_ill_arvalid_never_acked_seq
        // above, on the write side (FSM parked in WRITE_REQ forever).
        issue_reset(2);
    endtask
endclass

//=============================================================
// 5.7 Stress / Back-to-Back
//=============================================================
class DataBus_str_continuous_min_latency_loads_seq extends DataBus_base_seq; // TC_STR_01
    `uvm_object_utils(DataBus_str_continuous_min_latency_loads_seq)
    int unsigned num_txns = 50;
    function new(string name = "DataBus_str_continuous_min_latency_loads_seq"); super.new(name); endfunction
    task body();
        for (int unsigned i = 0; i < num_txns; i++)
            issue_load(3'b010, i * 4, 2'b00, i, 0, 0);
    endtask
endclass

class DataBus_str_continuous_min_latency_stores_seq extends DataBus_base_seq; // TC_STR_02
    `uvm_object_utils(DataBus_str_continuous_min_latency_stores_seq)
    int unsigned num_txns = 50;
    function new(string name = "DataBus_str_continuous_min_latency_stores_seq"); super.new(name); endfunction
    task body();
        for (int unsigned i = 0; i < num_txns; i++)
            issue_store(3'b010, i * 4, i, 2'b00, 0, 0, 0);
    endtask
endclass

class DataBus_str_max_rate_mixed_seq extends DataBus_base_seq; // TC_STR_03
    `uvm_object_utils(DataBus_str_max_rate_mixed_seq)
    int unsigned num_txns = 50;
    function new(string name = "DataBus_str_max_rate_mixed_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;
        for (int unsigned i = 0; i < num_txns; i++) begin
            it = DataBus_seq_item::type_id::create("it");
            start_item(it);
            if (!it.randomize() with {
                op_type inside {OP_READ, OP_WRITE};
                ar_latency inside {[0:2]};
                r_latency  inside {[0:2]};
                aw_latency inside {[0:2]};
                w_latency  inside {[0:2]};
                b_latency  inside {[0:2]};
                axi_rresp dist {2'b00 := 80, 2'b01 := 7, 2'b10 := 7, 2'b11 := 6};
                axi_bresp dist {2'b00 := 80, 2'b01 := 7, 2'b10 := 7, 2'b11 := 6};
                alu_result[1:0] dist {2'b00 := 70, 2'b01 := 10, 2'b10 := 10, 2'b11 := 10};
            }) `uvm_error("SEQ", "randomize failed: str_max_rate_mixed")
            finish_item(it);
        end
    endtask
endclass
//=============================================================
// 5.8 Cond-coverage closure: ready asserted before valid
//=============================================================
class DataBus_dir_ready_before_valid_seq extends DataBus_base_seq; // TC_DIR_18
    `uvm_object_utils(DataBus_dir_ready_before_valid_seq)
    function new(string name = "DataBus_dir_ready_before_valid_seq"); super.new(name); endfunction
    task body();
        DataBus_seq_item it;

        // Read: arready asserted before arvalid rises
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type        == OP_READ;
            funct3         == 3'b010;
            alu_result     == 32'h0000_1B00;
            axi_rresp      == 2'b00;
            axi_rdata      == 32'hAAAA_5555;
            ar_ready_early == 1;
            never_ack_ar   == 0;
        }) `uvm_error("SEQ", "randomize failed: ready_before_valid read")
        finish_item(it);

        // Write: awready and wready both asserted before their valids rise
        it = DataBus_seq_item::type_id::create("it");
        start_item(it);
        if (!it.randomize() with {
            op_type        == OP_WRITE;
            funct3         == 3'b010;
            alu_result     == 32'h0000_1B04;
            rd2            == 32'h5555_AAAA;
            axi_bresp      == 2'b00;
            aw_ready_early == 1;
            w_ready_early  == 1;
            never_ack_w    == 0;
        }) `uvm_error("SEQ", "randomize failed: ready_before_valid write")
        finish_item(it);
    endtask
endclass
`endif // DATABUS_SEQ_SV
