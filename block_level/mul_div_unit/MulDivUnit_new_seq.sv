`ifndef MULDIVUNIT_NEW_SEQ_SV
`define MULDIVUNIT_NEW_SEQ_SV

// ================================================================
// Base class: helpers shared by every new sequence.
// Include AFTER MulDivUnit_seq.sv / MulDivUnit_coverage_fix_seq.sv
//   n_txns : number of loop iterations (test sets it, +UVM_TESTCOUNT)
//   op_sel : index into all_ops (0 MUL,1 MULH,2 MULU,3 MULSU,
//            4 DIV,5 DIVU,6 REM,7 REMU)
//   mode   : sequence-specific selector
// ================================================================
class MulDivUnit_new_base_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_new_base_seq)

    int unsigned n_txns = 48;
    int unsigned op_sel = 0;
    int unsigned mode   = 0;

    logic [5:0] all_ops [8];
    logic [5:0] mul_ops [4];
    logic [5:0] div_ops [4];

    function new(string name = "MulDivUnit_new_base_seq");
        super.new(name);
        all_ops[0] = `ALU_MUL;  all_ops[1] = `ALU_MULH;
        all_ops[2] = `ALU_MULU; all_ops[3] = `ALU_MULSU;
        all_ops[4] = `ALU_DIV;  all_ops[5] = `ALU_DIVU;
        all_ops[6] = `ALU_REM;  all_ops[7] = `ALU_REMU;
        mul_ops[0] = `ALU_MUL;  mul_ops[1] = `ALU_MULH;
        mul_ops[2] = `ALU_MULU; mul_ops[3] = `ALU_MULSU;
        div_ops[0] = `ALU_DIV;  div_ops[1] = `ALU_DIVU;
        div_ops[2] = `ALU_REM;  div_ops[3] = `ALU_REMU;
    endfunction

    // ------------------------------------------------------------
    // Opcode classification
    // ------------------------------------------------------------
    function bit is_mul_opc(logic [5:0] c);
        return (c == `ALU_MUL || c == `ALU_MULH ||
                c == `ALU_MULU || c == `ALU_MULSU);
    endfunction

    function bit is_div_opc(logic [5:0] c);
        return (c == `ALU_DIV || c == `ALU_DIVU ||
                c == `ALU_REM || c == `ALU_REMU);
    endfunction

    function bit is_md_opc(logic [5:0] c);
        return is_mul_opc(c) || is_div_opc(c);
    endfunction

    function logic [5:0] rnd_invalid();
        logic [5:0] c;
        c = $urandom_range(0, 63);
        while (is_md_opc(c)) c = $urandom_range(0, 63);
        return c;
    endfunction

    // ------------------------------------------------------------
    // Mirrors every shortcut branch of the current RTL
    // ------------------------------------------------------------
    function bit is_shortcut(logic [5:0] c, logic [31:0] a, logic [31:0] b);
        logic [31:0] abs_a, abs_b;
        abs_a = a[31] ? (~a + 1'b1) : a;
        abs_b = b[31] ? (~b + 1'b1) : b;
        if (is_mul_opc(c)) begin
            if (a == 32'h0 || b == 32'h0) return 1'b1;
            if (c == `ALU_MUL &&
                (a == 32'h1 || b == 32'h1 ||
                 a == 32'hFFFF_FFFF || b == 32'hFFFF_FFFF)) return 1'b1;
            if (c == `ALU_MULH &&
                (a == 32'hFFFF_FFFF || b == 32'hFFFF_FFFF)) return 1'b1;
            if ((c == `ALU_MULH || c == `ALU_MULU || c == `ALU_MULSU) &&
                (a == 32'h1 || b == 32'h1)) return 1'b1;
            return 1'b0;
        end
        if (is_div_opc(c)) begin
            if (b == 32'h0) return 1'b1;
            if ((c == `ALU_DIV || c == `ALU_REM) &&
                a == 32'h8000_0000 && b == 32'hFFFF_FFFF) return 1'b1;
            if (a == 32'h0) return 1'b1;
            if (b == 32'h1) return 1'b1;
            if (a == b)     return 1'b1;
            if ((c == `ALU_DIVU || c == `ALU_REMU) && (a < b)) return 1'b1;
            if ((c == `ALU_DIV  || c == `ALU_REM)  && (abs_a < abs_b)) return 1'b1;
        end
        return 1'b0;
    endfunction

    // ------------------------------------------------------------
    // Operand generators
    // ------------------------------------------------------------
    function logic [31:0] rnd_val(int unsigned style);
        logic [31:0] v;
        case (style % 6)
            0:       v = $urandom_range(2, 255);
            1:       v = $urandom_range(256, 65535);
            2:       v = $urandom;
            3:       v = (32'h1 << $urandom_range(2, 30)) + $urandom_range(0, 3);
            4:       v = $urandom | 32'h4000_0000;
            default: v = $urandom_range(2, 100);
        endcase
        return v;
    endfunction

    function logic [31:0] corner_val();
        case ($urandom_range(0, 7))
            0: return 32'h0000_0000;
            1: return 32'h0000_0001;
            2: return 32'hFFFF_FFFF;
            3: return 32'h8000_0000;
            4: return 32'h7FFF_FFFF;
            5: return 32'h0000_0002;
            6: return 32'hFFFF_FFFE;
            default: return 32'h8000_0001;
        endcase
    endfunction

    // operands that are guaranteed NOT to take any shortcut (full
    // 32-iteration path). idx steers sign/magnitude on the first try.
    function void gen_normal(input  logic [5:0]  op,
                             input  int unsigned idx,
                             output logic [31:0] a,
                             output logic [31:0] b);
        int unsigned tries;
        for (tries = 0; tries < 64; tries++) begin
            a = rnd_val(tries == 0 ? idx     : $urandom);
            b = rnd_val(tries == 0 ? idx / 3 : $urandom);
            if ((tries == 0) ? ((idx & 1) != 0) : ($urandom_range(0, 1) == 1))
                a = ~a + 1'b1;
            if ((tries == 0) ? ((idx & 2) != 0) : ($urandom_range(0, 1) == 1))
                b = ~b + 1'b1;
            if (!is_shortcut(op, a, b)) return;
        end
        a = 32'd123457;
        b = 32'd1013;
    endfunction

    // mixed corner / random operands, optionally corner heavy
    function void pick_operands(output logic [31:0] a,
                                output logic [31:0] b,
                                input  bit heavy);
        int unsigned r;
        r = $urandom_range(0, 9);
        a = (r < (heavy ? 7 : 2)) ? corner_val() : $urandom;
        r = $urandom_range(0, 9);
        b = (r < (heavy ? 7 : 2)) ? corner_val() : $urandom;
        if ($urandom_range(0, 9) == 9) b = a;
    endfunction

    // shortcut operand builders (v = 0..7)
    function void mul_variant(input int unsigned v,
                              inout logic [31:0] a,
                              inout logic [31:0] b);
        case (v)
            0: a = 32'h0;
            1: b = 32'h0;
            2: a = 32'h1;
            3: b = 32'h1;
            4: a = 32'hFFFF_FFFF;
            5: b = 32'hFFFF_FFFF;
            6: begin a = 32'h0; b = 32'h0; end
            default: begin a = 32'h1; b = 32'hFFFF_FFFF; end
        endcase
    endfunction

    function void div_variant(input logic [5:0] op,
                              input int unsigned v,
                              inout logic [31:0] a,
                              inout logic [31:0] b);
        bit unsig;
        unsig = (op == `ALU_DIVU || op == `ALU_REMU);
        case (v)
            0: b = 32'h0;
            1: begin a = 32'h8000_0000; b = 32'hFFFF_FFFF; end
            2: a = 32'h0;
            3: b = 32'h1;
            4: b = a;
            5: begin
                a = $urandom_range(2, 200);
                b = $urandom_range(300, 70000);
                if (!unsig && $urandom_range(0, 1)) a = ~a + 1'b1;
                if (!unsig && $urandom_range(0, 1)) b = ~b + 1'b1;
            end
            6: begin a = 32'h0; b = 32'h0; end
            default: begin
                a = $urandom_range(2, 1000);
                b = $urandom | 32'h8000_0000;
            end
        endcase
    endfunction

    // ------------------------------------------------------------
    // Item senders
    //   hold   : keep inputs valid through completion (+1 cycle)
    //   gap    : idle cycles before the item is driven
    //   rst_at : assert reset on busy cycle N after load (0 = off)
    //   scr    : scramble inputs for N cycles after load (0 = off)
    // ------------------------------------------------------------
    task send(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b,
              bit hold = 1'b0, int unsigned gap = 0,
              int unsigned rst_at = 0, int unsigned scr = 0);
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("item");
        start_item(item);
        item.alu_ctrl        = ctrl;
        item.rd_1            = a;
        item.rd_2            = b;
        item.rst_n           = 1'b1;
        item.hold_req        = hold;
        item.gap_cycles      = gap;
        item.rst_at_cycle    = rst_at;
        item.scramble_cycles = scr;
        finish_item(item);
    endtask

    task send_reset(int unsigned gap = 0);
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("rst_item");
        start_item(item);
        item.alu_ctrl        = 6'h0;
        item.rd_1            = 32'h0;
        item.rd_2            = 32'h0;
        item.rst_n           = 1'b0;
        item.hold_req        = 1'b0;
        item.gap_cycles      = gap;
        item.rst_at_cycle    = 0;
        item.scramble_cycles = 0;
        finish_item(item);
    endtask

    task send_invalid(int unsigned gap = 0);
        send(rnd_invalid(), $urandom, $urandom, 1'b0, gap);
    endtask

    task body();
    endtask
endclass


// ================================================================
// TC16-23: per-opcode result test (full-iteration path)
// ================================================================
class MulDivUnit_op_result_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_op_result_seq)
    function new(string name = "MulDivUnit_op_result_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        op = all_ops[op_sel];
        // directed extremes
        send(op, 32'h7FFF_FFFF, 32'h7FFF_FFFE);
        send(op, 32'h8000_0000, 32'h7FFF_FFFF);
        send(op, 32'h8000_0000, 32'h8000_0001);
        send(op, 32'hFFFF_FFFE, 32'h0000_0003);
        send(op, 32'h0000_0003, 32'hFFFF_FFFE);
        send(op, 32'hDEAD_BEEF, 32'h1234_5678);
        send(op, 32'h1234_5678, 32'hDEAD_BEEF);
        send(op, 32'h8000_0000, 32'hFFFF_FFFE);
        // random, non-shortcut, all four sign combinations
        for (int unsigned i = 0; i < n_txns; i++) begin
            gen_normal(op, i, a, b);
            send(op, a, b, 1'b0, i % 3);
        end
    endtask
endclass


// ================================================================
// TC24-27: shortcut tests
//   mode 0 = MUL group, 1 = all DIV group, 2 = DIVU/REMU, 3 = DIV/REM
// ================================================================
class MulDivUnit_shortcut_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_shortcut_seq)
    function new(string name = "MulDivUnit_shortcut_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  ops_l [$];
        logic [31:0] a, b;
        int unsigned per, reps;
        case (mode)
            0: foreach (mul_ops[k]) ops_l.push_back(mul_ops[k]);
            1: foreach (div_ops[k]) ops_l.push_back(div_ops[k]);
            2: begin ops_l.push_back(`ALU_DIVU); ops_l.push_back(`ALU_REMU); end
            default: begin ops_l.push_back(`ALU_DIV); ops_l.push_back(`ALU_REM); end
        endcase
        per  = ops_l.size() * 8;
        reps = (n_txns + per - 1) / per;
        for (int unsigned r = 0; r < reps; r++)
            foreach (ops_l[k])
                for (int unsigned v = 0; v < 8; v++) begin
                    a = $urandom;
                    b = $urandom;
                    if (mode == 0) mul_variant(v, a, b);
                    else           div_variant(ops_l[k], v, a, b);
                    send(ops_l[k], a, b);
                end
    endtask
endclass


// ================================================================
// TC28-29: iteration test (mode 0 = MUL group, 1 = DIV group)
// Varies multiplier bit density / quotient length so every one of
// the 32 iterations sees both branch outcomes.
// ================================================================
class MulDivUnit_iteration_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_iteration_seq)
    function new(string name = "MulDivUnit_iteration_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        int unsigned k;
        for (int unsigned i = 0; i < n_txns; i++) begin
            k = 1 + (i / 4) % 30;
            if (mode == 0) begin
                op = mul_ops[i % 4];
                gen_normal(op, i, a, b);
                case ((i / 4) % 4)
                    0: b = 32'h1 << k;
                    1: b = ~(32'h1 << k);
                    2: b = $urandom;
                    default: b = 32'h5555_5555 << (k % 2);
                endcase
            end else begin
                op = div_ops[i % 4];
                a  = $urandom | 32'h4000_0000;
                b  = ($urandom | 32'h2) >> (i % 30);
                if (i & 1) a = ~a + 1'b1;
                if (i & 2) b = ~b + 1'b1;
            end
            if (is_shortcut(op, a, b)) gen_normal(op, i, a, b);
            send(op, a, b);
        end
    endtask
endclass


// ================================================================
// TC30-31: bit pattern test (mode 0 = MUL group, 1 = DIV group)
// ================================================================
class MulDivUnit_bit_pattern_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_bit_pattern_seq)
    logic [31:0] pat [16];
    function new(string name = "MulDivUnit_bit_pattern_seq");
        super.new(name);
        pat[0]  = 32'hFFFF_FFFF; pat[1]  = 32'hAAAA_AAAA;
        pat[2]  = 32'h5555_5555; pat[3]  = 32'h0F0F_0F0F;
        pat[4]  = 32'hF0F0_F0F0; pat[5]  = 32'h00FF_00FF;
        pat[6]  = 32'hFF00_FF00; pat[7]  = 32'h0000_FFFF;
        pat[8]  = 32'hFFFF_0000; pat[9]  = 32'h8000_0001;
        pat[10] = 32'h7FFF_FFFE; pat[11] = 32'h8000_0000;
        pat[12] = 32'h7FFF_FFFF; pat[13] = 32'hDEAD_BEEF;
        pat[14] = 32'hCAFE_BABE; pat[15] = 32'h1234_5678;
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = (mode == 0) ? mul_ops[i % 4] : div_ops[i % 4];
            if (i < n_txns / 2) begin
                a = pat[i % 16];
                b = pat[(i * 5 + 3) % 16];
            end else begin
                a = pat[(i * 3) % 16];
                b = (i & 1) ? (32'h1 << (i % 32)) : ~(32'h1 << (i % 32));
            end
            send(op, a, b);
        end
    endtask
endclass


// ================================================================
// TC32: md_req must pulse once per instruction (held inputs,
//       all 8 opcodes, normal + shortcut)
// ================================================================
class MulDivUnit_md_req_once_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_md_req_once_seq)
    function new(string name = "MulDivUnit_md_req_once_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] a, b;
        int unsigned reps;
        reps = (n_txns + 23) / 24;
        for (int unsigned r = 0; r < reps; r++)
            for (int unsigned o = 0; o < 8; o++) begin
                gen_normal(all_ops[o], r * 8 + o, a, b);
                send(all_ops[o], a, b, 1'b1);               // held normal
                send(all_ops[o], $urandom, 32'h0, 1'b1);    // held shortcut
                gen_normal(all_ops[o], r * 8 + o + 1, a, b);
                send(all_ops[o], a, b, 1'b0);               // unheld normal
            end
    endtask
endclass


// ================================================================
// TC33: hold instruction, then an unheld op right after (catches
//       "next item never loads" failure)
// ================================================================
class MulDivUnit_hold_instruction_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_hold_instruction_seq)
    function new(string name = "MulDivUnit_hold_instruction_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = all_ops[$urandom_range(0, 7)];
            if (i % 3 == 0) begin
                a = $urandom; b = 32'h0;                    // shortcut
            end else
                gen_normal(op, i, a, b);                    // full path
            send(op, a, b, 1'b1);
            op = all_ops[$urandom_range(0, 7)];
            gen_normal(op, i + 7, a, b);
            send(op, a, b, 1'b0, $urandom_range(0, 2));
        end
    endtask
endclass


// ================================================================
// TC34: back-to-back different opcodes, all 64 ordered pairs
// ================================================================
class MulDivUnit_back_to_back_opcode_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_back_to_back_opcode_seq)
    function new(string name = "MulDivUnit_back_to_back_opcode_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] a, b;
        int unsigned i, j;
        for (int unsigned p = 0; p < n_txns; p++) begin
            i = p % 8;
            j = (p / 8) % 8;
            gen_normal(all_ops[i], p, a, b);
            send(all_ops[i], a, b, ((i + j) % 3 == 0));
            if (p % 5 == 4) begin
                send(all_ops[j], $urandom, 32'h0);          // shortcut second
            end else begin
                gen_normal(all_ops[j], p + 1, a, b);
                send(all_ops[j], a, b);
            end
        end
    endtask
endclass


// ================================================================
// TC35: operand latching - live inputs are scrambled (random opcode
//       and operands) while the op runs. Result must still match
//       the operands captured at load. Scramble always ends well
//       before completion so it cannot look like a new instruction.
// ================================================================
class MulDivUnit_operand_latching_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_operand_latching_seq)
    function new(string name = "MulDivUnit_operand_latching_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = all_ops[i % 8];
            gen_normal(op, i, a, b);
            send(op, a, b, 1'b0, 0, 0, (i % 4 == 3) ? 0 : $urandom_range(1, 24));
        end
    endtask
endclass


// ================================================================
// TC36: idle transition - op, then 1-3 non-MD opcodes (idle),
//       op_issued must clear and busy must not reappear
// ================================================================
class MulDivUnit_idle_transition_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_idle_transition_seq)
    function new(string name = "MulDivUnit_idle_transition_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = all_ops[i % 8];
            if (i % 3 == 2) begin
                a = $urandom; b = 32'h0;
            end else
                gen_normal(op, i, a, b);
            send(op, a, b, (i % 4 == 0));
            repeat (1 + (i % 3)) send_invalid(i % 4);
        end
    endtask
endclass


// ================================================================
// TC37-40: reset tests
//   mode 0 = reset while idle
//   mode 1 = reset at cycle N of a MUL-group op
//   mode 2 = reset at cycle N of a DIV-group op
//   mode 3 = reset during a shortcut op
// Each reset is followed by a full recovery op.
// ================================================================
class MulDivUnit_reset_sweep_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_reset_sweep_seq)
    function new(string name = "MulDivUnit_reset_sweep_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        int unsigned k;
        for (int unsigned i = 0; i < n_txns; i++) begin
            case (mode)
                0: begin
                    send_reset(40 + (i % 4));           // let previous op finish first
                    if (i % 5 == 0) send_reset(0);      // double reset
                    op = all_ops[i % 8];
                    gen_normal(op, i, a, b);
                    send(op, a, b);
                end
                1, 2: begin
                    op = (mode == 1) ? mul_ops[i % 4] : div_ops[i % 4];
                    gen_normal(op, i, a, b);
                    k = 1 + (i * 5) % 35;               // 1..35 sweeps whole op
                    send(op, a, b, 1'b0, i % 3, k);
                    gen_normal(op, i + 1, a, b);        // recovery
                    send(op, a, b);
                end
                default: begin
                    op = all_ops[i % 8];
                    a  = $urandom;
                    b  = (i & 1) ? 32'h0 : 32'h1;
                    if (is_shortcut(op, a, b) == 1'b0) b = 32'h0;
                    k  = 1 + (i % 3);                   // 1,2,3
                    send(op, a, b, 1'b0, 0, k);
                    send(op, a, b);                     // recovery: same shortcut
                end
            endcase
        end
    endtask
endclass


// ================================================================
// TC41: result stability - op, then long idle with non-MD opcodes
//       (A04 watches md_result stay stable after busy falls)
// ================================================================
class MulDivUnit_result_stability_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_result_stability_seq)
    function new(string name = "MulDivUnit_result_stability_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = all_ops[i % 8];
            if (i % 4 == 3) begin
                a = $urandom; b = 32'h0;
            end else
                gen_normal(op, i, a, b);
            send(op, a, b);
            send_invalid(3 + (i % 6));
            if (i % 2) send_invalid(0);
        end
    endtask
endclass


// ================================================================
// TC42: invalid alu_ctrl sweep - every non-MD value, DUT must stay idle
// ================================================================
class MulDivUnit_invalid_alu_ctrl_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_invalid_alu_ctrl_seq)
    function new(string name = "MulDivUnit_invalid_alu_ctrl_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  c;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            c = i % 64;
            if (is_md_opc(c)) c = rnd_invalid();
            pick_operands(a, b, 1'b0);
            send(c, a, b, 1'b0, i % 2);
        end
        // sanity: every valid opcode still works afterwards
        for (int unsigned o = 0; o < 8; o++) begin
            gen_normal(all_ops[o], o, a, b);
            send(all_ops[o], a, b);
        end
    endtask
endclass


// ================================================================
// TC43: recovery after invalid opcode (invalid, then valid op)
// ================================================================
class MulDivUnit_recovery_after_invalid_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_recovery_after_invalid_seq)
    function new(string name = "MulDivUnit_recovery_after_invalid_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        for (int unsigned i = 0; i < n_txns; i++) begin
            send_invalid(i % 3);
            if (i % 4 == 0) send_invalid(0);
            op = all_ops[i % 8];
            if (i % 2) begin
                a = (i % 4 == 1) ? $urandom : 32'h0;
                b = (i % 4 == 1) ? 32'h0    : $urandom;
            end else
                gen_normal(op, i, a, b);
            send(op, a, b, (i % 5 == 0));
        end
    endtask
endclass


// ================================================================
// TC44: same instruction re-issued (identical opcode + operands,
//       issued twice with an idle bubble), normal + shortcut,
//       held + unheld, all 8 opcodes
// ================================================================
class MulDivUnit_same_instruction_reissue_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_same_instruction_reissue_seq)
    function new(string name = "MulDivUnit_same_instruction_reissue_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        bit          h;
        for (int unsigned i = 0; i < n_txns; i++) begin
            op = all_ops[i % 8];
            h  = ((i / 16) % 2 == 1);
            if ((i / 8) % 2 == 0) begin
                gen_normal(op, i, a, b);
            end else if (i % 2) begin
                a = $urandom; b = 32'h0;
            end else begin
                a = 32'h0; b = $urandom;
            end
            send(op, a, b, h);
            send(op, a, b, !h);     // identical re-issue
        end
    endtask
endclass


// ================================================================
// Extra bulk traffic appended to the OLD tests
//   mode 0 mixed | 1 DIV only | 2 MUL only | 3 mixed + hold_req
//   mode 4 mixed + random mid-op resets | 5 corner heavy
// ================================================================
class MulDivUnit_extra_seq extends MulDivUnit_new_base_seq;
    `uvm_object_utils(MulDivUnit_extra_seq)
    function new(string name = "MulDivUnit_extra_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0]  op;
        logic [31:0] a, b;
        bit          hold;
        int unsigned rst_at;
        for (int unsigned i = 0; i < n_txns; i++) begin
            case (mode)
                1:       op = div_ops[$urandom_range(0, 3)];
                2:       op = mul_ops[$urandom_range(0, 3)];
                default: op = all_ops[$urandom_range(0, 7)];
            endcase
            pick_operands(a, b, (mode == 5));
            hold   = (mode == 3) && ($urandom_range(0, 3) == 0);
            rst_at = (mode == 4 && (i % 6 == 5)) ? $urandom_range(1, 36) : 0;
            send(op, a, b, hold, $urandom_range(0, 2), rst_at);
        end
    endtask
endclass

`endif
