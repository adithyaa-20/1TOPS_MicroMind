`ifndef DATABUS_AXI4LITE_SEQ_SV
`define DATABUS_AXI4LITE_SEQ_SV

//=================================================================
// REQ-side sequences
//=================================================================

class req_base_seq extends uvm_sequence #(req_transaction);
    `uvm_object_utils(req_base_seq)
    function new(string name = "req_base_seq");
        super.new(name);
    endfunction
endclass

// TC_SAN_01 : one aligned word load, then one aligned word store
class sanity_load_store_seq extends req_base_seq;
    `uvm_object_utils(sanity_load_store_seq)
    function new(string name = "sanity_load_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;

        req = req_transaction::type_id::create("req");
        start_item(req);
        req.force_aligned = 1;
        assert(req.randomize() with { mem_r == 1; mem_wr == 0; funct3[1:0] == 2'b10; });
        finish_item(req);

        req = req_transaction::type_id::create("req");
        start_item(req);
        req.force_aligned = 1;
        assert(req.randomize() with { mem_r == 0; mem_wr == 1; funct3[1:0] == 2'b10; });
        finish_item(req);
    endtask
endclass

// TC_DIR_01 : word_load_okay
class word_load_seq extends req_base_seq;
    `uvm_object_utils(word_load_seq)
    function new(string name = "word_load_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        req.force_aligned = 1;
        assert(req.randomize() with { mem_r == 1; mem_wr == 0; funct3[1:0] == 2'b10; });
        finish_item(req);
    endtask
endclass

// TC_DIR_02 / TC_DIR_03 : byte_load_signed / byte_load_unsigned, sweeps
// all 4 byte lanes via alu_result[1:0]
class byte_load_seq extends req_base_seq;
    `uvm_object_utils(byte_load_seq)
    rand bit unsigned_load;
    function new(string name = "byte_load_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int lane = 0; lane < 4; lane++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                mem_r == 1; mem_wr == 0;
                funct3[1:0] == 2'b00;
                funct3[2]   == unsigned_load;
                alu_result[1:0] == lane;
            });
            finish_item(req);
        end
    endtask
endclass

// TC_DIR_04 : half_load_signed_unsigned, both byte-addr[1] values, both signs
class half_load_seq extends req_base_seq;
    `uvm_object_utils(half_load_seq)
    function new(string name = "half_load_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int sgn = 0; sgn < 2; sgn++) begin
            for (int half = 0; half < 2; half++) begin
                req = req_transaction::type_id::create("req");
                start_item(req);
                assert(req.randomize() with {
                    mem_r == 1; mem_wr == 0;
                    funct3[1:0] == 2'b01;
                    funct3[2]   == sgn;
                    alu_result[0]   == 1'b0;
                    alu_result[1]   == half;
                });
                finish_item(req);
            end
        end
    endtask
endclass

// TC_DIR_06 : byte_store_all_lanes
class byte_store_seq extends req_base_seq;
    `uvm_object_utils(byte_store_seq)
    function new(string name = "byte_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int lane = 0; lane < 4; lane++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                mem_r == 0; mem_wr == 1;
                funct3[1:0] == 2'b00;
                alu_result[1:0] == lane;
            });
            finish_item(req);
        end
    endtask
endclass

// TC_DIR_07 : half_store_both_lanes
class half_store_seq extends req_base_seq;
    `uvm_object_utils(half_store_seq)
    function new(string name = "half_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int half = 0; half < 2; half++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                mem_r == 0; mem_wr == 1;
                funct3[1:0] == 2'b01;
                alu_result[0] == 1'b0;
                alu_result[1] == half;
            });
            finish_item(req);
        end
    endtask
endclass

// TC_DIR_08 : word_store
class word_store_seq extends req_base_seq;
    `uvm_object_utils(word_store_seq)
    function new(string name = "word_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        req.force_aligned = 1;
        assert(req.randomize() with { mem_r == 0; mem_wr == 1; funct3[1:0] == 2'b10; });
        finish_item(req);
    endtask
endclass

// TC_DIR_12 : misaligned_half_load
class misaligned_half_load_seq extends req_base_seq;
    `uvm_object_utils(misaligned_half_load_seq)
    function new(string name = "misaligned_half_load_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            mem_r == 1; mem_wr == 0;
            funct3[1:0] == 2'b01;
            alu_result[0] == 1'b1;
        });
        finish_item(req);
    endtask
endclass

// TC_DIR_13 : misaligned_word_store
class misaligned_word_store_seq extends req_base_seq;
    `uvm_object_utils(misaligned_word_store_seq)
    function new(string name = "misaligned_word_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            mem_r == 0; mem_wr == 1;
            funct3[1:0] == 2'b10;
            alu_result[1:0] != 2'b00;
        });
        finish_item(req);
    endtask
endclass

// misaligned_half_store : half-word store at an odd address
class misaligned_half_store_seq extends req_base_seq;
    `uvm_object_utils(misaligned_half_store_seq)
    function new(string name = "misaligned_half_store_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            mem_r == 0; mem_wr == 1;
            funct3[1:0] == 2'b01;
            alu_result[0] == 1'b1;
        });
        finish_item(req);
    endtask
endclass

// TC_DIR_14 : simultaneous_read_write_request (mem_r and mem_wr both high;
// RTL if/else-if priority means only the read path is taken)
class simultaneous_rw_seq extends req_base_seq;
    `uvm_object_utils(simultaneous_rw_seq)
    function new(string name = "simultaneous_rw_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        req = req_transaction::type_id::create("req");
        start_item(req);
        req.force_aligned = 1;
        assert(req.randomize() with { mem_r == 1; mem_wr == 1; funct3[1:0] == 2'b10; });
        finish_item(req);
    endtask
endclass

// TC_CORN_01 / TC_CORN_02 : addr_all_zero / addr_max
class corner_addr_seq extends req_base_seq;
    `uvm_object_utils(corner_addr_seq)
    rand bit is_store;
    function new(string name = "corner_addr_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;

        req = req_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            mem_r == !is_store; mem_wr == is_store;
            funct3[1:0] == 2'b10;
            alu_result == 32'h0000_0000;
        });
        finish_item(req);

        req = req_transaction::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            mem_r == !is_store; mem_wr == is_store;
            funct3[1:0] == 2'b10;
            alu_result == 32'hFFFF_FFFC;
        });
        finish_item(req);
    endtask
endclass

// TC_CORN_03 : half_addr_boundary - alternate aligned/misaligned halfword
class half_addr_boundary_seq extends req_base_seq;
    `uvm_object_utils(half_addr_boundary_seq)
    function new(string name = "half_addr_boundary_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int i = 0; i < 8; i++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                mem_r == 1; mem_wr == 0;
                funct3[1:0] == 2'b01;
                alu_result[0] == (i % 2);
            });
            finish_item(req);
        end
    endtask
endclass

// TC_CORN_04 : word_addr_all_offsets - sweep alu_result[1:0] 00/01/10/11
class word_addr_offsets_seq extends req_base_seq;
    `uvm_object_utils(word_addr_offsets_seq)
    function new(string name = "word_addr_offsets_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int off = 0; off < 4; off++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                mem_r == 1; mem_wr == 0;
                funct3[1:0] == 2'b10;
                alu_result[1:0] == off;
            });
            finish_item(req);
        end
    endtask
endclass

// TC_CORN_07 : back_to_back_load_store - alternating load/store, no idle gap
// beyond what the driver naturally inserts while waiting for stall_d.
class back_to_back_ls_seq extends req_base_seq;
    `uvm_object_utils(back_to_back_ls_seq)
    int unsigned num_pairs = 20;
    function new(string name = "back_to_back_ls_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        for (int i = 0; i < num_pairs; i++) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            req.force_aligned = 1;
            assert(req.randomize() with { mem_r == 1; mem_wr == 0; funct3[1:0] == 2'b10; });
            finish_item(req);

            req = req_transaction::type_id::create("req");
            start_item(req);
            req.force_aligned = 1;
            assert(req.randomize() with { mem_r == 0; mem_wr == 1; funct3[1:0] == 2'b10; });
            finish_item(req);
        end
    endtask
endclass

// TC_RAND_01 : fully constrained-random req stream
class random_req_seq extends req_base_seq;
    `uvm_object_utils(random_req_seq)
    int unsigned num_txns = 500;
    function new(string name = "random_req_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        repeat (num_txns) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize());
            finish_item(req);
        end
    endtask
endclass

// TC_RAND_02 : unconstrained per-cycle toggle (driver still gates on
// stall_d, so this degenerates to back-to-back fully-random requests)
class random_toggle_seq extends req_base_seq;
    `uvm_object_utils(random_toggle_seq)
    int unsigned num_cycles = 2000;
    function new(string name = "random_toggle_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        repeat (num_cycles) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize());
            finish_item(req);
        end
    endtask
endclass

// TC_CRAND_01 : weighted_size_and_alignment (50% word/30% half/20% byte,
// 80% aligned / 20% misaligned for the chosen size)
class weighted_size_align_seq extends req_base_seq;
    `uvm_object_utils(weighted_size_align_seq)
    int unsigned num_txns = 300;
    function new(string name = "weighted_size_align_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        bit [1:0] size_sel;
        bit       align_sel;
        repeat (num_txns) begin
            void'(std::randomize(size_sel) with { size_sel dist {2'b10 := 50, 2'b01 := 30, 2'b00 := 20}; });
            void'(std::randomize(align_sel) with { align_sel dist {1 := 80, 0 := 20}; });

            req = req_transaction::type_id::create("req");
            start_item(req);
            req.force_aligned    = align_sel;
            req.force_misaligned = !align_sel;
            assert(req.randomize() with { funct3[1:0] == size_sel; });
            finish_item(req);
        end
    endtask
endclass

// TC_STR_01 / TC_STR_02 : continuous min-latency loads or stores
class stress_uniform_seq extends req_base_seq;
    `uvm_object_utils(stress_uniform_seq)
    bit is_store = 0;
    int unsigned num_txns = 10000;
    function new(string name = "stress_uniform_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        repeat (num_txns) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            req.force_aligned = 1;
            assert(req.randomize() with {
                mem_r == !is_store; mem_wr == is_store;
                funct3[1:0] == 2'b10;
            });
            finish_item(req);
        end
    endtask
endclass

// TC_STR_03 : max_rate_mixed_errors_and_misalignment
class stress_mixed_seq extends req_base_seq;
    `uvm_object_utils(stress_mixed_seq)
    int unsigned num_txns = 5000;
    function new(string name = "stress_mixed_seq");
        super.new(name);
    endfunction
    task body();
        req_transaction req;
        repeat (num_txns) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            assert(req.randomize());
            finish_item(req);
        end
    endtask
endclass

//=================================================================
// AXI_SD-side sequences
//=================================================================

class axi_base_seq extends uvm_sequence #(axi_sd_transaction);
    `uvm_object_utils(axi_base_seq)
    function new(string name = "axi_base_seq");
        super.new(name);
    endfunction
endclass

// Minimal, always-OKAY, zero-latency subordinate. Used as the default
// background responder for directed request-side tests, and for
// TC_CORN_06 (zero_wait_all_channels) / TC_SAN_01.
class axi_min_latency_okay_seq extends axi_base_seq;
    `uvm_object_utils(axi_min_latency_okay_seq)
    int unsigned num_txns = 1000;
    function new(string name = "axi_min_latency_okay_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        repeat (num_txns) begin
            cfg = axi_sd_transaction::type_id::create("cfg");
            start_item(cfg);
            assert(cfg.randomize() with {
                ar_ready_delay == 0; r_valid_delay == 0; rresp == AXI_OKAY_C;
                aw_ready_delay == 0; w_ready_delay == 0; b_valid_delay == 0; bresp == AXI_OKAY_C;
                aw_w_order == AW_FIRST;
                never_ar_ready == 0; never_w_ready == 0;
            });
            finish_item(cfg);
        end
    endtask
endclass

// TC_DIR_05 : read_error_slverr
class axi_read_error_seq extends axi_base_seq;
    `uvm_object_utils(axi_read_error_seq)
    function new(string name = "axi_read_error_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { rresp == AXI_SLVERR_C; ar_ready_delay == 0; r_valid_delay == 0; });
        finish_item(cfg);
    endtask
endclass

// TC_DIR_11 : write_error_decerr
class axi_write_error_seq extends axi_base_seq;
    `uvm_object_utils(axi_write_error_seq)
    function new(string name = "axi_write_error_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with {
            bresp == AXI_DECERR_C; aw_w_order == AW_FIRST;
            aw_ready_delay == 0; w_ready_delay == 0; b_valid_delay == 0;
        });
        finish_item(cfg);
    endtask
endclass

// TC_DIR_09 / TC_CORN_05 : aw_before_w / aw_w_same_cycle
class axi_aw_before_w_seq extends axi_base_seq;
    `uvm_object_utils(axi_aw_before_w_seq)
    function new(string name = "axi_aw_before_w_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { aw_w_order == AW_FIRST; bresp == AXI_OKAY_C; });
        finish_item(cfg);
    endtask
endclass

// TC_DIR_10 : w_before_aw
class axi_w_before_aw_seq extends axi_base_seq;
    `uvm_object_utils(axi_w_before_aw_seq)
    function new(string name = "axi_w_before_aw_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { aw_w_order == W_FIRST; bresp == AXI_OKAY_C; });
        finish_item(cfg);
    endtask
endclass



// TC_CORN_05 : aw_w_same_cycle
class axi_same_cycle_seq extends axi_base_seq;
    `uvm_object_utils(axi_same_cycle_seq)
    function new(string name = "axi_same_cycle_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { aw_w_order == SAME_CYCLE; bresp == AXI_OKAY_C; });
        finish_item(cfg);
    endtask
endclass

// TC_CRAND_02 : weighted_resp_and_latency
class axi_weighted_resp_latency_seq extends axi_base_seq;
    `uvm_object_utils(axi_weighted_resp_latency_seq)
    int unsigned num_txns = 500;
    function new(string name = "axi_weighted_resp_latency_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        repeat (num_txns) begin
            cfg = axi_sd_transaction::type_id::create("cfg");
            start_item(cfg);
            assert(cfg.randomize());
            finish_item(cfg);
        end
    endtask
endclass

// TC_DIR_XX : bounded ready-signal delays on AR/AW/W to exercise the
// valid=1,ready=0 -> valid=1,ready=1 transition for cond coverage on
// lines 374 (ar), 430 (aw), 442 (w). Unlike axi_never_ar_ready_seq /
// axi_never_w_ready_seq, delays are bounded so the transaction still
// completes and the test does not rely on the watchdog.
class axi_ready_delay_seq extends axi_base_seq;
    `uvm_object_utils(axi_ready_delay_seq)
    function new(string name = "axi_ready_delay_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with {
            ar_ready_delay inside {[2:5]};
            aw_ready_delay inside {[2:5]};
            w_ready_delay  inside {[2:5]};
            w_ready_delay <= aw_ready_delay;
            r_valid_delay  == 0;
            b_valid_delay  == 0;
            rresp == AXI_OKAY_C;
            bresp == AXI_OKAY_C;
        });
        finish_item(cfg);
    endtask
endclass

// NEW - COND coverage: exercises (arvalid,arready)=(0,1),
// (awvalid,awready)=(0,1), (wvalid,wready)=(0,1) - ready asserted
// before the DUT ever raises the matching valid. Targets lines
// 374/430/442, the "ready-before-valid" arm that a reactive
// (wait-for-valid-first) responder can never produce on its own.
class axi_ready_before_valid_seq extends axi_base_seq;
    `uvm_object_utils(axi_ready_before_valid_seq)
    function new(string name = "axi_ready_before_valid_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with {
            ar_ready_before_valid == 1;
            aw_ready_before_valid == 1;
            w_ready_before_valid  == 1;
            rresp == AXI_OKAY_C;
            bresp == AXI_OKAY_C;
            never_ar_ready == 0; never_w_ready == 0;
        });
        finish_item(cfg);
    endtask
endclass

// NEW - COND coverage: exercises (rvalid,rready)=(1,0) and
// (bvalid,bready)=(1,0) - valid asserted before the DUT has reached
// READ_DATA/WRITE_RESP (i.e. before the DUT's own rready/bready go
// high). Targets lines 392/466.
class axi_early_response_seq extends axi_base_seq;
    `uvm_object_utils(axi_early_response_seq)
    function new(string name = "axi_early_response_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with {
            early_rvalid == 1;
            early_bvalid == 1;
            ar_ready_delay == 0; aw_ready_delay == 0; w_ready_delay == 0;
            rresp == AXI_OKAY_C;
            bresp == AXI_OKAY_C;
            never_ar_ready == 0; never_w_ready == 0;
        });
        finish_item(cfg);
    endtask
endclass

class axi_exokay_seq extends axi_base_seq;
    `uvm_object_utils(axi_exokay_seq)
    function new(string name = "axi_exokay_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { rresp == AXI_EXOKAY_C; bresp == AXI_EXOKAY_C; ar_ready_delay == 0; aw_ready_delay == 0; w_ready_delay == 0; });
        finish_item(cfg);
    endtask
endclass

// TC_ILL_04 : arvalid_never_acked
class axi_never_ar_ready_seq extends axi_base_seq;
    `uvm_object_utils(axi_never_ar_ready_seq)
    function new(string name = "axi_never_ar_ready_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { never_ar_ready == 1; });
        finish_item(cfg);
    endtask
endclass

// TC_ILL_05 : w_never_acked (AW completes normally, W never does)
class axi_never_w_ready_seq extends axi_base_seq;
    `uvm_object_utils(axi_never_w_ready_seq)
    function new(string name = "axi_never_w_ready_seq");
        super.new(name);
    endfunction
    task body();
        axi_sd_transaction cfg;
        cfg = axi_sd_transaction::type_id::create("cfg");
        start_item(cfg);
        assert(cfg.randomize() with { never_w_ready == 1; aw_ready_delay == 0; aw_w_order == AW_FIRST; });
        finish_item(cfg);
    endtask
endclass

//=================================================================
// Virtual sequences : coordinate req + axi_sd stimulus
//
// FIX (stale refactor): axi_sd_agent's single "sqr" was split into
// independent r_sqr/w_sqr (see axi_sd_agent), and databus_vsequencer
// was updated to match (axi_r_sqr/axi_w_sqr). These virtual sequences
// were never updated alongside that change - they still forked exactly
// one axi_sd_transaction stream into a single p_sequencer.axi_sqr,
// which no longer exists. Since axi_sd_driver now has two independent
// consumers (service_read_channel <- r_sqr, service_write_channel <-
// w_sqr), feeding only one of them left the other channel's driver
// task permanently blocked in get_next_item(), hanging any read (or
// write) transaction on that channel forever and preventing run_phase
// from ever completing. Each virtual sequence below now forks an
// independent response stream into axi_r_sqr AND axi_w_sqr.
//=================================================================

class databus_vseq_base extends uvm_sequence;
    `uvm_object_utils(databus_vseq_base)
    `uvm_declare_p_sequencer(databus_vsequencer)
    function new(string name = "databus_vseq_base");
        super.new(name);
    endfunction
endclass

// Runs a background always-OKAY/zero-latency AXI responder in parallel
// with any req-side directed sequence. Used by most directed tests.
class vseq_directed_with_default_axi extends databus_vseq_base;

    `uvm_object_utils(vseq_directed_with_default_axi)

    req_base_seq req_seq;

    function new(string name = "vseq_directed_with_default_axi");
        super.new(name);
    endfunction

    task body();
        axi_min_latency_okay_seq axi_r_seq, axi_w_seq;
        axi_r_seq = axi_min_latency_okay_seq::type_id::create("axi_r_seq");
        axi_r_seq.num_txns = 200;
        axi_w_seq = axi_min_latency_okay_seq::type_id::create("axi_w_seq");
        axi_w_seq.num_txns = 200;

        // FIX: previously used join, which blocks until ALL forked
        // branches finish. The background AXI responders are configured
        // for 200 iterations each, but a directed test's req_seq usually
        // issues only 1-8 transactions and then returns immediately. Once
        // real traffic stops, axi_sd_driver's service_read_channel /
        // service_write_channel each sit blocked at
        // "do @(vif.cb); while (!vif.cb.axi_arvalid/axi_wvalid/axi_awvalid);"
        // waiting for arvalid/awvalid/wvalid that will never come again,
        // so axi_r_seq/axi_w_seq never reach their 200th iteration and
        // never finish. That left this task (and therefore vseq.start(),
        // and therefore the whole test) blocked forever, with the test
        // only ever ending via the base-class watchdog timing out - not
        // because anything was slow, but because it never returned at all.
        // join_any + disable fork lets the task return as soon as the
        // real request-side sequence (req_seq) completes, and kills off
        // the now-unneeded background AXI responder branches.
        fork
            axi_r_seq.start(p_sequencer.axi_r_sqr);
            axi_w_seq.start(p_sequencer.axi_w_sqr);
            begin
                if (req_seq != null) req_seq.start(p_sequencer.req_sqr);
            end
        join_any
        disable fork;
    endtask

endclass

// TC_RAND_01 : random req stream against weighted-response/latency AXI
class vseq_random extends databus_vseq_base;

    `uvm_object_utils(vseq_random)
    int unsigned num_txns = 500;

    function new(string name = "vseq_random");
        super.new(name);
    endfunction

    task body();
        random_req_seq                req_seq;
        axi_weighted_resp_latency_seq axi_r_seq, axi_w_seq;

        req_seq = random_req_seq::type_id::create("req_seq");
        req_seq.num_txns = num_txns;
        axi_r_seq = axi_weighted_resp_latency_seq::type_id::create("axi_r_seq");
        axi_r_seq.num_txns = num_txns;
        axi_w_seq = axi_weighted_resp_latency_seq::type_id::create("axi_w_seq");
        axi_w_seq.num_txns = num_txns;

        fork
            axi_r_seq.start(p_sequencer.axi_r_sqr);
            axi_w_seq.start(p_sequencer.axi_w_sqr);
            req_seq.start(p_sequencer.req_sqr);
        join_any
        disable fork;
    endtask

endclass

// TC_CRAND_01 / TC_CRAND_02 : constrained-random combined stream
class vseq_constrained_random extends databus_vseq_base;

    `uvm_object_utils(vseq_constrained_random)
    int unsigned num_txns = 300;

    function new(string name = "vseq_constrained_random");
        super.new(name);
    endfunction

    task body();
        weighted_size_align_seq       req_seq;
        axi_weighted_resp_latency_seq axi_r_seq, axi_w_seq;

        req_seq = weighted_size_align_seq::type_id::create("req_seq");
        req_seq.num_txns = num_txns;
        axi_r_seq = axi_weighted_resp_latency_seq::type_id::create("axi_r_seq");
        axi_r_seq.num_txns = num_txns;
        axi_w_seq = axi_weighted_resp_latency_seq::type_id::create("axi_w_seq");
        axi_w_seq.num_txns = num_txns;

        fork
            axi_r_seq.start(p_sequencer.axi_r_sqr);
            axi_w_seq.start(p_sequencer.axi_w_sqr);
            req_seq.start(p_sequencer.req_sqr);
        join_any
        disable fork;
    endtask

endclass

// TC_STR_03 : max-rate mixed stress against weighted-response AXI
class vseq_stress_mixed extends databus_vseq_base;

    `uvm_object_utils(vseq_stress_mixed)

    function new(string name = "vseq_stress_mixed");
        super.new(name);
    endfunction

    task body();
        stress_mixed_seq              req_seq;
        axi_weighted_resp_latency_seq axi_r_seq, axi_w_seq;

        req_seq = stress_mixed_seq::type_id::create("req_seq");
        axi_r_seq = axi_weighted_resp_latency_seq::type_id::create("axi_r_seq");
        axi_r_seq.num_txns = 5000;
        axi_w_seq = axi_weighted_resp_latency_seq::type_id::create("axi_w_seq");
        axi_w_seq.num_txns = 5000;

        fork
            axi_r_seq.start(p_sequencer.axi_r_sqr);
            axi_w_seq.start(p_sequencer.axi_w_sqr);
            req_seq.start(p_sequencer.req_sqr);
        join_any
        disable fork;
    endtask

endclass

`endif
