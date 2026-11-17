`ifndef PC_SEQ_SV
`define PC_SEQ_SV

// Base sequence
class Pc_base_seq extends uvm_sequence #(Pc_seq_item);
    `uvm_object_utils(Pc_base_seq)
    function new(string name = "Pc_base_seq");
        super.new(name);
    endfunction
endclass

// Reset sequence - explicitly asserts and deasserts reset
class Pc_reset_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_reset_seq)
    function new(string name = "Pc_reset_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (3) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b0;
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
        req = Pc_seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with { rst_n == 1'b1; pc_src == `PC_NEXT_IN; });
        finish_item(req);
    endtask
endclass

// Directed sequence: drive every pc_src value once, no freeze
class Pc_all_src_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_all_src_seq)
    function new(string name = "Pc_all_src_seq");
        super.new(name);
    endfunction

    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        Pc_seq_item req;
        foreach (srcs[i]) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_src      == srcs[i];
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: pc_freeze asserted, pc_current must hold
class Pc_freeze_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_freeze_seq)
    function new(string name = "Pc_freeze_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (5) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_freeze   == 1'b1;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: buffer_full asserted, pc_current must hold
class Pc_buffer_full_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_buffer_full_seq)
    function new(string name = "Pc_buffer_full_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (5) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_freeze   == 1'b0;
                buffer_full == 1'b1;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: illegal / default pc_src encoding (e.g. 3'd5, 3'd6, 3'd7)
class Pc_illegal_src_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_illegal_src_seq)
    function new(string name = "Pc_illegal_src_seq");
        super.new(name);
    endfunction

    task body();
        bit [`PC_SRC_WIDTH-1:0] illegal[3] = '{3'd5, 3'd6, 3'd7};
        Pc_seq_item req;
        foreach (illegal[i]) begin
            req = Pc_seq_item::type_id::create("req");
            req.c_pc_src_legal.constraint_mode(0); // allow out-of-range pc_src past c_pc_src_legal
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_src      == illegal[i];
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Fully random sequence for closing remaining coverage
class Pc_random_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_random_seq)

    rand int unsigned num_items;
    constraint c_num_items { num_items inside {[50:100]}; }

    function new(string name = "Pc_random_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (num_items) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with { rst_n == 1'b1; });
            finish_item(req);
        end
    endtask
endclass


// ===================== ADDED SEQUENCES =====================

// Directed-sequence base: send() drives one fully specified item, counts items
class Pc_dir_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_dir_seq)
    int unsigned n_sent;
    function new(string name = "Pc_dir_seq");
        super.new(name);
    endfunction

    task send(bit a_rst = 1'b1,
              bit [`PC_SRC_WIDTH-1:0] a_src = `PC_NEXT_IN,
              bit a_frz = 1'b0,
              bit a_full = 1'b0,
              bit [`PC_WIDTH-1:0] a_tgt  = '0,
              bit [`PC_WIDTH-1:0] a_jalr = '0,
              bit [`PC_WIDTH-1:0] a_mret = '0,
              bit [`PC_WIDTH-1:0] a_trap = '0);
        Pc_seq_item req;
        req = Pc_seq_item::type_id::create("req");
        start_item(req);
        req.rst_n       = a_rst;
        req.pc_src      = a_src;
        req.pc_freeze   = a_frz;
        req.buffer_full = a_full;
        req.pc_target   = a_tgt;
        req.jalr_pc     = a_jalr;
        req.mret_pc     = a_mret;
        req.trap_pc     = a_trap;
        finish_item(req);
        n_sent++;
    endtask

    // Same, with distinct aligned data on all four sources (k selects the set)
    task drive(bit [`PC_SRC_WIDTH-1:0] a_src, bit a_frz, bit a_full, int k, bit a_rst = 1'b1);
        send(a_rst, a_src, a_frz, a_full,
             32'h1000 + k*32'h40, 32'h2000 + k*32'h40,
             32'h3000 + k*32'h40, 32'h4000 + k*32'h40);
    endtask

    task post_body();
        `uvm_info("SEQ_CNT", $sformatf("%s: %0d items", get_type_name(), n_sent), UVM_LOW)
    endtask
endclass

// 1. pc_freeze held with every pc_src: hold must win, data on sources ignored
class Pc_freeze_all_src_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_freeze_all_src_seq)
    function new(string name = "Pc_freeze_all_src_seq"); super.new(name); endfunction
    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        foreach (srcs[i]) begin
            drive(srcs[i], 1'b0, 1'b0, i);
            repeat (3) drive(srcs[i], 1'b1, 1'b0, i+8);
        end
        drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);
    endtask
endclass

// 2. buffer_full held with every pc_src
class Pc_buffer_full_all_src_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_buffer_full_all_src_seq)
    function new(string name = "Pc_buffer_full_all_src_seq"); super.new(name); endfunction
    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        foreach (srcs[i]) begin
            drive(srcs[i], 1'b0, 1'b0, i);
            repeat (3) drive(srcs[i], 1'b0, 1'b1, i+8);
        end
        drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);
    endtask
endclass

// 3. freeze + buffer_full combined, released one at a time
class Pc_freeze_and_full_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_freeze_and_full_seq)
    function new(string name = "Pc_freeze_and_full_seq"); super.new(name); endfunction
    task body();
        repeat (2) drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);
        repeat (3) drive(`PC_TARGET,  1'b1, 1'b1, 1);
        repeat (2) drive(`PC_TARGET,  1'b0, 1'b1, 2);
        repeat (2) drive(`PC_TARGET,  1'b1, 1'b0, 3);
        repeat (2) drive(`PC_TARGET,  1'b0, 1'b0, 4);
    endtask
endclass

// 4. Every ordered pair of pc_src values back to back (25 pairs)
class Pc_src_pair_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_src_pair_seq)
    function new(string name = "Pc_src_pair_seq"); super.new(name); endfunction
    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        foreach (srcs[a]) foreach (srcs[b]) begin
            drive(srcs[a], 1'b0, 1'b0, a);
            drive(srcs[b], 1'b0, 1'b0, b);
        end
    endtask
endclass

// 5. Reset priority: mid-run reset with every src, and during freeze / full / both
class Pc_reset_priority_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_reset_priority_seq)
    function new(string name = "Pc_reset_priority_seq"); super.new(name); endfunction
    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        bit fz[3] = '{1'b1, 1'b0, 1'b1};
        bit bf[3] = '{1'b0, 1'b1, 1'b1};
        foreach (srcs[i]) begin
            drive(`PC_TARGET, 1'b0, 1'b0, i);
            drive(srcs[i],    1'b0, 1'b0, i, 1'b0);   // reset asserted
            drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);        // release
        end
        foreach (fz[i]) begin
            drive(`PC_TARGET, 1'b0, 1'b0, 7);
            drive(`PC_TARGET, fz[i], bf[i], 7, 1'b0); // reset during hold
            drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);
        end
    endtask
endclass

// 6. Wrap-around, carry chains and unaligned PCs through the +4 adder
class Pc_wrap_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_wrap_seq)
    function new(string name = "Pc_wrap_seq"); super.new(name); endfunction
    task body();
        bit [`PC_WIDTH-1:0] v[8] = '{32'hFFFF_FFF8, 32'hFFFF_FFFF, 32'hFFFF_FFFE, 32'h0000_FFFC,
                                     32'h00FF_FFFC, 32'h0FFF_FFFC, 32'h7FFF_FFFC, 32'h7FFF_FFFF};
        foreach (v[i]) begin
            send(1'b1, `PC_TARGET, 1'b0, 1'b0, v[i]);
            repeat (3) send();
        end
    endtask
endclass

// 7. Data patterns on pc_target / jalr_pc / mret_pc / trap_pc
class Pc_target_pattern_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_target_pattern_seq)
    function new(string name = "Pc_target_pattern_seq"); super.new(name); endfunction

    task send_pat(int s, bit [`PC_WIDTH-1:0] pat);
        bit [`PC_SRC_WIDTH-1:0] srcs4[4] = '{`PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        bit [`PC_WIDTH-1:0] d[4];
        foreach (d[j]) d[j] = ~pat;   // other sources carry the inverse
        d[s] = pat;
        send(1'b1, srcs4[s], 1'b0, 1'b0, d[0], d[1], d[2], d[3]);
    endtask

    task body();
        bit [`PC_WIDTH-1:0] one = 1;
        for (int s = 0; s < 4; s++) begin
            for (int i = 0; i < `PC_WIDTH; i++) send_pat(s, one << i);     // walking 1
            for (int i = 0; i < `PC_WIDTH; i++) send_pat(s, ~(one << i));  // walking 0
            send_pat(s, {(`PC_WIDTH/2){2'b10}});
            send_pat(s, {(`PC_WIDTH/2){2'b01}});
        end
    endtask
endclass

// 8. Freeze for N cycles, release, PC resumes from the held value
class Pc_freeze_release_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_freeze_release_seq)
    function new(string name = "Pc_freeze_release_seq"); super.new(name); endfunction
    task body();
        int n[5] = '{1, 2, 4, 8, 16};
        foreach (n[i]) begin
            drive(`PC_TARGET, 1'b0, 1'b0, i);
            repeat (n[i]) drive(`JALR_PC, 1'b1, 1'b0, i+8);
            drive(`PC_NEXT_IN, 1'b0, 1'b0, 0);
        end
    endtask
endclass

// 9. 64 consecutive sequential increments (crosses 0x1000 carry)
class Pc_sequential_run_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_sequential_run_seq)
    function new(string name = "Pc_sequential_run_seq"); super.new(name); endfunction
    task body();
        send(1'b1, `PC_TARGET, 1'b0, 1'b0, 32'h0000_0F00);
        repeat (64) send();
    endtask
endclass

// 10. Illegal pc_src while running, frozen and buffer-full (default arm)
class Pc_illegal_src_freeze_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_illegal_src_freeze_seq)
    function new(string name = "Pc_illegal_src_freeze_seq"); super.new(name); endfunction
    task body();
        bit [`PC_SRC_WIDTH-1:0] ill[3] = '{3'd5, 3'd6, 3'd7};
        send(1'b1, `PC_TARGET, 1'b0, 1'b0, 32'h0000_0200);
        foreach (ill[i]) begin
            drive(ill[i], 1'b0, 1'b0, i);
            drive(ill[i], 1'b1, 1'b0, i);
            drive(ill[i], 1'b0, 1'b1, i);
            drive(ill[i], 1'b0, 1'b0, i);
        end
    endtask
endclass

// 11. Stress: 1000 random items, freeze/full 25% each, reset 2%
class Pc_stress_seq extends Pc_dir_seq;
    `uvm_object_utils(Pc_stress_seq)
    function new(string name = "Pc_stress_seq"); super.new(name); endfunction
    task body();
        Pc_seq_item req;
        repeat (1000) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       dist {1'b1 := 98, 1'b0 := 2};
                pc_freeze   dist {1'b0 := 75, 1'b1 := 25};
                buffer_full dist {1'b0 := 75, 1'b1 := 25};
            });
            finish_item(req);
            n_sent++;
        end
    endtask
endclass

`endif
