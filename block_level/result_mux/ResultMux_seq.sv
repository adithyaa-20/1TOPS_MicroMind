`ifndef RESULTMUX_SEQ_SV
`define RESULTMUX_SEQ_SV


// ──────────────────────────────────────────────
// 1. Random sequence (main coverage driver)
// ──────────────────────────────────────────────
class ResultMux_random_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_random_seq)

    int unsigned num_transactions = 200;

    function new(string name = "ResultMux_random_seq");
        super.new(name);
    endfunction

    task body();
        ResultMux_seq_item item;
        repeat (num_transactions) begin
            item = ResultMux_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("RAND_FAIL", "ResultMux_random_seq: randomize failed")
            finish_item(item);
        end
    endtask
endclass

// ──────────────────────────────────────────────
// 2. Directed: exercise every result_src bin
//    with boundary input values (0x0 and 0xFFFFFFFF)
// ──────────────────────────────────────────────
class ResultMux_directed_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_directed_seq)

    function new(string name = "ResultMux_directed_seq");
        super.new(name);
    endfunction

    // Drive one transaction with fixed src and a chosen data value
    task drive_one(logic [2:0] src, logic [31:0] data_val);
        ResultMux_seq_item item = ResultMux_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize())
            `uvm_fatal("RAND_FAIL", "ResultMux_directed_seq: randomize failed")
        item.result_src_ie = src;
        // Route data_val into the relevant port; others stay random
        case (src)
            `RESULT_ALU      : item.alu_result  = data_val;
            `RESULT_MEM      : item.rd_mem      = data_val;
            `RESULT_NEXT_ADDR: item.pc_next     = data_val;
            `RESULT_TARGET   : item.pc_target   = data_val;
            `RESULT_IMM_EX   : item.imm_ex      = data_val;
            `RESULT_MD       : item.md_result   = data_val;
            `RESULT_CSR      : item.csr_rdata   = data_val;
            default: ; // default case – data_val not used
        endcase
        finish_item(item);
    endtask

    task body();
        logic [2:0] srcs [8] = '{
            `RESULT_ALU, `RESULT_MEM, `RESULT_NEXT_ADDR, `RESULT_TARGET,
            `RESULT_IMM_EX, `RESULT_MD, `RESULT_CSR, 3'b111
        };
        logic [31:0] corners [2] = '{32'h0000_0000, 32'hFFFF_FFFF};

        foreach (srcs[i])
            foreach (corners[j])
                drive_one(srcs[i], corners[j]);
    endtask
endclass

// ──────────────────────────────────────────────
// 3. Default-case sequence (result_src = 3'b111)
// ──────────────────────────────────────────────
class ResultMux_default_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_default_seq)

    function new(string name = "ResultMux_default_seq");
        super.new(name);
    endfunction

    task body();
        ResultMux_seq_item item;
        repeat (10) begin
            item = ResultMux_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { result_src_ie == 3'b111; })
                `uvm_fatal("RAND_FAIL", "ResultMux_default_seq: randomize failed")
            finish_item(item);
        end
    endtask
endclass


// ══════════════════════════════════════════════════════════════
//  NEW SEQUENCES
// ══════════════════════════════════════════════════════════════

// ──────────────────────────────────────────────
// Base class: helper tasks shared by the new directed sequences.
// Fields are assigned directly (no randomize) so every value is known.
// Input order everywhere: alu, mem, pc_next, pc_target, imm, md, csr
// ──────────────────────────────────────────────
class ResultMux_base_seq extends uvm_sequence #(ResultMux_seq_item);

    function new(string name = "ResultMux_base_seq");
        super.new(name);
    endfunction

    // Map a select value to the index (0..6) of the input it should pick; -1 = default
    function int idx_of(logic [2:0] src);
        case (src)
            `RESULT_ALU      : return 0;
            `RESULT_MEM      : return 1;
            `RESULT_NEXT_ADDR: return 2;
            `RESULT_TARGET   : return 3;
            `RESULT_IMM_EX   : return 4;
            `RESULT_MD       : return 5;
            `RESULT_CSR      : return 6;
            default          : return -1;
        endcase
    endfunction

    // Drive one transaction with fully specified values
    task send(logic [2:0] src,
              logic [31:0] a, logic [31:0] m, logic [31:0] pn, logic [31:0] pt,
              logic [31:0] im, logic [31:0] md, logic [31:0] c);
        ResultMux_seq_item item = ResultMux_seq_item::type_id::create("item");
        start_item(item);
        item.result_src_ie = src;
        item.alu_result    = a;
        item.rd_mem        = m;
        item.pc_next       = pn;
        item.pc_target     = pt;
        item.imm_ex        = im;
        item.md_result     = md;
        item.csr_rdata     = c;
        finish_item(item);
    endtask

    // Same, with the 7 data inputs supplied as an array
    task send_arr(logic [2:0] src, logic [31:0] d [7]);
        send(src, d[0], d[1], d[2], d[3], d[4], d[5], d[6]);
    endtask

    // Selected input = sel_val, every other input = other_val
    task send_sel(logic [2:0] src, logic [31:0] sel_val, logic [31:0] other_val);
        logic [31:0] d [7];
        int idx;
        foreach (d[i]) d[i] = other_val;
        idx = idx_of(src);
        if (idx >= 0) d[idx] = sel_val;
        send_arr(src, d);
    endtask

    // Every input random, fixed select
    task send_rand(logic [2:0] src);
        logic [31:0] d [7];
        foreach (d[i]) d[i] = $urandom;
        send_arr(src, d);
    endtask

    // Seven different, recognisable constants (one per input)
    task send_unique(logic [2:0] src);
        send(src, 32'hA1A1_0001, 32'hB2B2_0002, 32'hC3C3_0003, 32'hD4D4_0004,
                  32'hE5E5_0005, 32'hF6F6_0006, 32'h1727_0007);
    endtask
endclass

// ──────────────────────────────────────────────
// 4. Sanity: one transaction per select value, unique data  (8)
// ──────────────────────────────────────────────
class ResultMux_sanity_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_sanity_seq)
    function new(string name = "ResultMux_sanity_seq"); super.new(name); endfunction

    task body();
        for (int s = 0; s < 8; s++) send_unique(s[2:0]);
    endtask
endclass

// ──────────────────────────────────────────────
// 5. Corner: all-0 / all-1 / alternating inputs, every select  (8 x 4 = 32)
// ──────────────────────────────────────────────
class ResultMux_corner_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_corner_seq)
    function new(string name = "ResultMux_corner_seq"); super.new(name); endfunction

    task body();
        for (int s = 0; s < 8; s++) begin
            send(s[2:0], 32'h0, 32'h0, 32'h0, 32'h0, 32'h0, 32'h0, 32'h0);
            send(s[2:0], 32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'hFFFF_FFFF,
                         32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'hFFFF_FFFF);
            send(s[2:0], 32'h0, 32'hFFFF_FFFF, 32'h0, 32'hFFFF_FFFF,
                         32'h0, 32'hFFFF_FFFF, 32'h0);
            send(s[2:0], 32'hFFFF_FFFF, 32'h0, 32'hFFFF_FFFF, 32'h0,
                         32'hFFFF_FFFF, 32'h0, 32'hFFFF_FFFF);
        end
    endtask
endclass

// ──────────────────────────────────────────────
// 6. Isolation: selected input is the opposite of all others  (8 x 4 = 32)
// ──────────────────────────────────────────────
class ResultMux_isolation_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_isolation_seq)
    function new(string name = "ResultMux_isolation_seq"); super.new(name); endfunction

    task body();
        logic [31:0] sel_p [4] = '{32'h0, 32'hFFFF_FFFF, 32'h5A5A_5A5A, 32'hA5A5_A5A5};
        logic [31:0] oth_p [4] = '{32'hFFFF_FFFF, 32'h0, 32'hA5A5_A5A5, 32'h5A5A_5A5A};
        for (int s = 0; s < 8; s++)
            foreach (sel_p[p])
                send_sel(s[2:0], sel_p[p], oth_p[p]);
    endtask
endclass

// ──────────────────────────────────────────────
// 7. Walking 1 / walking 0 on the selected input  (8 x 32 x 2 = 512)
//    Others held at the opposite constant to expose cross-talk.
// ──────────────────────────────────────────────
class ResultMux_walking_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_walking_seq)
    function new(string name = "ResultMux_walking_seq"); super.new(name); endfunction

    task body();
        for (int s = 0; s < 8; s++)
            for (int b = 0; b < 32; b++) begin
                send_sel(s[2:0],   (32'h1 << b), 32'h0);
                send_sel(s[2:0], ~(32'h1 << b), 32'hFFFF_FFFF);
            end
    endtask
endclass

// ──────────────────────────────────────────────
// 8. Transition: every select -> select change, incl. repeats  (64 x 2 = 128)
// ──────────────────────────────────────────────
class ResultMux_transition_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_transition_seq)
    function new(string name = "ResultMux_transition_seq"); super.new(name); endfunction

    task body();
        for (int a = 0; a < 8; a++)
            for (int b = 0; b < 8; b++) begin
                send_unique(a[2:0]);
                send_unique(b[2:0]);
            end
    endtask
endclass

// ──────────────────────────────────────────────
// 9. No-history: A -> B -> A with identical data  (8 x 7 x 3 = 168)
// ──────────────────────────────────────────────
class ResultMux_no_history_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_no_history_seq)
    function new(string name = "ResultMux_no_history_seq"); super.new(name); endfunction

    task body();
        for (int a = 0; a < 8; a++)
            for (int b = 0; b < 8; b++)
                if (a != b) begin
                    send_unique(a[2:0]);
                    send_unique(b[2:0]);
                    send_unique(a[2:0]);
                end
    endtask
endclass

// ──────────────────────────────────────────────
// 10. Select bit-flip: flip each of the 3 select bits  (8 x 3 x 2 = 48)
// ──────────────────────────────────────────────
class ResultMux_bitflip_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_bitflip_seq)
    function new(string name = "ResultMux_bitflip_seq"); super.new(name); endfunction

    task body();
        logic [2:0] a_v, f_v;
        for (int a = 0; a < 8; a++)
            for (int k = 0; k < 3; k++) begin
                a_v = a[2:0];
                f_v = a_v ^ (3'b001 << k);
                send_unique(a_v);
                send_unique(f_v);
            end
    endtask
endclass

// ──────────────────────────────────────────────
// 11. Hold: select + selected data fixed, other inputs random  (8 x 25 = 200)
// ──────────────────────────────────────────────
class ResultMux_hold_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_hold_seq)
    function new(string name = "ResultMux_hold_seq"); super.new(name); endfunction

    task body();
        logic [31:0] d [7];
        logic [31:0] sel_val;
        int idx;
        for (int s = 0; s < 8; s++) begin
            sel_val = $urandom;
            idx     = idx_of(s[2:0]);
            repeat (25) begin
                foreach (d[i]) d[i] = $urandom;
                if (idx >= 0) d[idx] = sel_val;
                send_arr(s[2:0], d);
            end
        end
    endtask
endclass

// ──────────────────────────────────────────────
// 12. Default sweep: select 3'b111 with many data patterns  (16 + 64 = 80)
// ──────────────────────────────────────────────
class ResultMux_default_sweep_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_default_sweep_seq)
    function new(string name = "ResultMux_default_sweep_seq"); super.new(name); endfunction

    task body();
        logic [31:0] d [7];
        // all inputs 0 / all inputs 1
        foreach (d[i]) d[i] = 32'h0;
        send_arr(3'b111, d);
        foreach (d[i]) d[i] = 32'hFFFF_FFFF;
        send_arr(3'b111, d);
        // one input high, rest low  /  one input low, rest high
        for (int k = 0; k < 7; k++) begin
            foreach (d[i]) d[i] = 32'h0;
            d[k] = 32'hFFFF_FFFF;
            send_arr(3'b111, d);
            foreach (d[i]) d[i] = 32'hFFFF_FFFF;
            d[k] = 32'h0;
            send_arr(3'b111, d);
        end
        // random data
        repeat (64) send_rand(3'b111);
    endtask
endclass

// ──────────────────────────────────────────────
// 13. X-propagation  (8 + 7 x 2 = 22)
//     a) X on every unselected input, selected input clean
//     b) X / Z bits on the select line
// ──────────────────────────────────────────────
class ResultMux_xprop_seq extends ResultMux_base_seq;
    `uvm_object_utils(ResultMux_xprop_seq)
    function new(string name = "ResultMux_xprop_seq"); super.new(name); endfunction

    task body();
        logic [31:0] xv;
        logic [2:0]  bad_sel [7];
        xv      = 'x;
        bad_sel = '{3'bxxx, 3'bzzz, 3'b0x0, 3'b1x1, 3'bx00, 3'b11z, 3'b01x};

        for (int s = 0; s < 8; s++)
            send_sel(s[2:0], $urandom, xv);

        foreach (bad_sel[i])
            repeat (2) send_rand(bad_sel[i]);
    endtask
endclass

// ──────────────────────────────────────────────
// 14. Stress: select changes every cycle, data weighted to corner values
//     (10% 0x0, 10% 0xFFFFFFFF, 80% random) so random hits corner crosses.
// ──────────────────────────────────────────────
class ResultMux_stress_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_stress_seq)

    int unsigned num_transactions = 1000;

    function new(string name = "ResultMux_stress_seq");
        super.new(name);
    endfunction

    task body();
        ResultMux_seq_item item;
        int prev_src = -1;
        repeat (num_transactions) begin
            item = ResultMux_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    result_src_ie != local::prev_src;
                    alu_result dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    rd_mem     dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    pc_next    dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    pc_target  dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    imm_ex     dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    md_result  dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                    csr_rdata  dist {32'h0 := 10, 32'hFFFF_FFFF := 10, [32'h1:32'hFFFF_FFFE] :/ 80};
                })
                `uvm_fatal("RAND_FAIL", "ResultMux_stress_seq: randomize failed")
            prev_src = item.result_src_ie;
            finish_item(item);
        end
    endtask
endclass

`endif
