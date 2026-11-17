// ============================================================
// TrapHandler_seq.sv — Sequences for TrapHandler (new RTL)
// ============================================================

`include "header.vh"

// Max random transactions (override at run time with +TH_TXNS=<n>)
`define TH_MAX_TXNS 25000

// Recognisable, all-different default values (catch wrong PC/mtval select)
`define TH_IFID_PC  32'h1111_1110
`define TH_IDEX_PC  32'h2222_2220
`define TH_CUR_PC   32'h3333_3330
`define TH_JALR_PC  32'h4444_4443
`define TH_INST     32'hDEAD_BEEF
`define TH_BAD      32'hBAD0_0001

`define TH_VAL_ARGS \
    input logic [31:0] ifid = `TH_IFID_PC, idex = `TH_IDEX_PC, cur = `TH_CUR_PC, \
                       jalr = `TH_JALR_PC, inst = `TH_INST, bad = `TH_BAD

// ------------------------------------------------------------
// Base sequence — random stimulus
// ------------------------------------------------------------
class TrapHandler_base_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_base_seq)

    int unsigned num_transactions = 100;

    function new(string name = "TrapHandler_base_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        repeat (num_transactions) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_base_seq

// ------------------------------------------------------------
// Directed-sequence base class with helper tasks
//   source bit order used by fire_v (LOWEST set bit wins among
//   exceptions, matching the RTL priority):
//   0 iaf, 1 ill, 2 ml, 3 ms, 4 lf, 5 sf, 6 iam, 7 ecall, 8 ebreak,
//   9 ext irq, 10 timer irq, 11 sw irq
// ------------------------------------------------------------
class TrapHandler_dir_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_dir_seq)

    function new(string name = "TrapHandler_dir_seq");
        super.new(name);
    endfunction

    // mie_bits value table used by sweeps
    function logic [31:0] mie_val(int i);
        case (i)
            0:       return 32'd0;
            1:       return `MEIE;
            2:       return `MTIE;
            3:       return `MSIE;
            4:       return (`MEIE | `MTIE);
            5:       return (`MEIE | `MSIE);
            6:       return (`MTIE | `MSIE);
            7:       return (`MEIE | `MTIE | `MSIE);
            default: return `MIE;
        endcase
    endfunction

    // Fully directed item: every field set explicitly, no randomize()
    task fire(
        input bit ill = 0, ml = 0, ms = 0, lf = 0, sf = 0, iaf = 0, iam = 0, ec = 0, eb = 0,
        input bit ext = 0, tmr = 0, sw = 0,
        input bit gmie = 1,
        input logic [31:0] mie = `MIE,
        `TH_VAL_ARGS);
        TrapHandler_seq_item item = TrapHandler_seq_item::type_id::create("item");
        item.illegal_inst                 = ill;
        item.misalign_load                = ml;
        item.misalign_store               = ms;
        item.load_fault                   = lf;
        item.store_fault                  = sf;
        item.instruction_access_fault     = iaf;
        item.instruction_address_misalign = iam;
        item.ecall                        = ec;
        item.ebreak                       = eb;
        item.irq_external                 = ext;
        item.irq_timer                    = tmr;
        item.irq_software                 = sw;
        item.global_mie                   = gmie;
        item.mie_bits                     = mie;
        item.if_id_pc_out                 = ifid;
        item.id_ex_pc_out                 = idex;
        item.current_pc                   = cur;
        item.jalr_pc                      = jalr;
        item.inst_out                     = inst;
        item.bad_address                  = bad;
        item.toggle_mode                  = 1;
        start_item(item);
        finish_item(item);
    endtask

    // Same, with the 12 sources given as a vector
    task fire_v(
        input bit [11:0] v,
        input bit gmie = 1,
        input logic [31:0] mie = `MIE,
        `TH_VAL_ARGS);
        fire(.iaf(v[0]), .ill(v[1]), .ml(v[2]), .ms(v[3]), .lf(v[4]), .sf(v[5]),
             .iam(v[6]), .ec(v[7]), .eb(v[8]), .ext(v[9]), .tmr(v[10]), .sw(v[11]),
             .gmie(gmie), .mie(mie),
             .ifid(ifid), .idex(idex), .cur(cur), .jalr(jalr), .inst(inst), .bad(bad));
    endtask

    // Constrained-random item: sources fixed, everything else random
    task rfire(
        input bit r_ill = 0, r_ml = 0, r_ms = 0, r_lf = 0, r_sf = 0, r_iaf = 0, r_iam = 0,
                  r_ec = 0, r_eb = 0, r_ext = 0, r_tmr = 0, r_sw = 0,
        input int r_gmie = -1,                 // -1 = random
        input bit r_mf = 0,                    // 1 = force mie_bits = r_mv
        input logic [31:0] r_mv = 0,
        input bit r_multi = 0);                // 1 = allow several sources
        TrapHandler_seq_item item = TrapHandler_seq_item::type_id::create("item");
        if (r_multi) item.c_one_hot_exception.constraint_mode(0);
        start_item(item);
        if (!item.randomize() with {
            illegal_inst                 == r_ill;
            misalign_load                == r_ml;
            misalign_store               == r_ms;
            load_fault                   == r_lf;
            store_fault                  == r_sf;
            instruction_access_fault     == r_iaf;
            instruction_address_misalign == r_iam;
            ecall                        == r_ec;
            ebreak                       == r_eb;
            irq_external                 == r_ext;
            irq_timer                    == r_tmr;
            irq_software                 == r_sw;
            if (r_gmie >= 0) global_mie == (r_gmie != 0);
            if (r_mf)        mie_bits   == r_mv;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(item);
    endtask

    // Sweep one interrupt-request combination (c[0]=ext c[1]=tmr c[2]=sw)
    // over global_mie {0,1} x 9 mie_bits values
    task irq_sweep(input bit [2:0] c);
        for (int g = 0; g < 2; g++)
            for (int m = 0; m < 9; m++)
                fire(.ext(c[0]), .tmr(c[1]), .sw(c[2]), .gmie(g != 0), .mie(mie_val(m)));
    endtask

endclass : TrapHandler_dir_seq

// Boilerplate macros
`define TH_SEQ_BEGIN(S) \
class S extends TrapHandler_dir_seq; \
    `uvm_object_utils(S) \
    function new(string name = `"S`"); super.new(name); endfunction \
    virtual task body();

`define TH_SEQ_END endtask endclass

// ============================================================
// Existing sequences (refactored onto the helpers)
// ============================================================

// ---- test 1: no trap ----
`TH_SEQ_BEGIN(TrapHandler_no_trap_seq)
    repeat (20) rfire();
    fire(.gmie(0));
    fire(.gmie(1));
    fire(.gmie(1), .mie(32'hFFFF_FFFF));
    fire(.gmie(0), .mie(0), .ifid(0), .idex(0), .cur(0), .jalr(0), .inst(0), .bad(0));
`TH_SEQ_END

// ---- test 9: external interrupt ----
`TH_SEQ_BEGIN(TrapHandler_ext_irq_seq)
    for (int i = 0; i < 10; i++)                       // enabled
        rfire(.r_ext(1), .r_gmie(1), .r_mf(1), .r_mv((i % 2) ? `MEIE : `MIE));
    repeat (5)                                         // global mask
        rfire(.r_ext(1), .r_gmie(0));
    for (int i = 0; i < 6; i++)                        // wrong enable
        rfire(.r_ext(1), .r_gmie(1), .r_mf(1),
              .r_mv((i % 3 == 0) ? `MTIE : (i % 3 == 1) ? `MSIE : 32'd0));
`TH_SEQ_END

// ---- test 10: timer interrupt ----
`TH_SEQ_BEGIN(TrapHandler_timer_irq_seq)
    for (int i = 0; i < 10; i++)
        rfire(.r_tmr(1), .r_gmie(1), .r_mf(1), .r_mv((i % 2) ? `MTIE : `MIE));
    repeat (5)
        rfire(.r_tmr(1), .r_gmie(0));
    for (int i = 0; i < 6; i++)
        rfire(.r_tmr(1), .r_gmie(1), .r_mf(1),
              .r_mv((i % 3 == 0) ? `MEIE : (i % 3 == 1) ? `MSIE : 32'd0));
`TH_SEQ_END

// ---- test 11: software interrupt ----
`TH_SEQ_BEGIN(TrapHandler_sw_irq_seq)
    for (int i = 0; i < 10; i++)
        rfire(.r_sw(1), .r_gmie(1), .r_mf(1), .r_mv((i % 2) ? `MSIE : `MIE));
    repeat (5)
        rfire(.r_sw(1), .r_gmie(0));
    for (int i = 0; i < 6; i++)
        rfire(.r_sw(1), .r_gmie(1), .r_mf(1),
              .r_mv((i % 3 == 0) ? `MEIE : (i % 3 == 1) ? `MTIE : 32'd0));
`TH_SEQ_END

// ---- tests 2..8: individual exceptions ----
`TH_SEQ_BEGIN(TrapHandler_iaf_seq)           // 2
    repeat (10) rfire(.r_iaf(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_illegal_seq)       // 3
    repeat (10) rfire(.r_ill(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_misalign_load_seq) // 4
    repeat (10) rfire(.r_ml(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_misalign_store_seq)// 5
    repeat (10) rfire(.r_ms(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_load_fault_seq)    // 6
    repeat (10) rfire(.r_lf(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_store_fault_seq)   // 6
    repeat (10) rfire(.r_sf(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_iam_seq)           // 7
    repeat (10) rfire(.r_iam(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ecall_seq)         // 8
    repeat (10) rfire(.r_ec(1));
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ebreak_seq)        // 8
    repeat (10) rfire(.r_eb(1));
`TH_SEQ_END

// ---- priority_seq (test 20): enabled interrupt + exception ----
`TH_SEQ_BEGIN(TrapHandler_priority_seq)
    for (int i = 0; i < 10; i++)
        rfire(.r_ext(1), .r_ill(1), .r_gmie(1), .r_mf(1), .r_mv((i % 2) ? `MEIE : `MIE), .r_multi(1));
    repeat (3) rfire(.r_tmr(1), .r_iaf(1), .r_gmie(1), .r_mf(1), .r_mv(`MTIE), .r_multi(1));
    repeat (3) rfire(.r_sw(1),  .r_ec(1),  .r_gmie(1), .r_mf(1), .r_mv(`MSIE), .r_multi(1));
`TH_SEQ_END

// ---- masked_irq_seq (tests 12-13) ----
`TH_SEQ_BEGIN(TrapHandler_masked_irq_seq)
    for (int i = 0; i < 6; i++)   // ext with wrong enable
        rfire(.r_ext(1), .r_gmie(1), .r_mf(1), .r_mv((i % 3 == 0) ? `MTIE : (i % 3 == 1) ? `MSIE : 32'd0));
    for (int i = 0; i < 6; i++)   // timer with wrong enable
        rfire(.r_tmr(1), .r_gmie(1), .r_mf(1), .r_mv((i % 3 == 0) ? `MEIE : (i % 3 == 1) ? `MSIE : 32'd0));
    for (int i = 0; i < 6; i++)   // sw with wrong enable
        rfire(.r_sw(1),  .r_gmie(1), .r_mf(1), .r_mv((i % 3 == 0) ? `MEIE : (i % 3 == 1) ? `MTIE : 32'd0));
    repeat (5)                    // all three, global mask off
        rfire(.r_ext(1), .r_tmr(1), .r_sw(1), .r_gmie(0), .r_multi(1));
`TH_SEQ_END

// ---- cond_close_seq (tests 14-15): valid but WRONG enable for the source ----
`TH_SEQ_BEGIN(TrapHandler_cond_close_seq)
    for (int s = 0; s < 3; s++)
        for (int k = 0; k < 2; k++)
            repeat (5)
                rfire(.r_ext(s == 0), .r_tmr(s == 1), .r_sw(s == 2), .r_gmie(1), .r_mf(1),
                      .r_mv((s == 0) ? (k ? `MTIE : `MSIE) :
                            (s == 1) ? (k ? `MEIE : `MSIE) : (k ? `MEIE : `MTIE)));
`TH_SEQ_END

// ---- mie_zero_cross_seq (tests 13-15): every source x gmie x mie value ----
`TH_SEQ_BEGIN(TrapHandler_mie_zero_cross_seq)
    for (int s = 0; s < 3; s++)
        for (int g = 0; g < 2; g++)
            for (int m = 0; m < 9; m++)
                rfire(.r_ext(s == 0), .r_tmr(s == 1), .r_sw(s == 2), .r_gmie(g), .r_mf(1), .r_mv(mie_val(m)));
`TH_SEQ_END

// ---- toggle_walk_seq (test 34): ifid, mie, inst, bad, gmie ----
`TH_SEQ_BEGIN(TrapHandler_toggle_walk_seq)
    for (int b = 0; b < 32; b++) begin
        logic [31:0] one = 32'd1 << b;
        // no trap: wide inputs walk 0->1->0
        fire(.gmie(b % 2 == 0), .mie(one),  .ifid(one),  .idex(~one), .cur(~one), .jalr(~one), .inst(~one), .bad(~one));
        fire(.gmie(b % 2 != 0), .mie(~one), .ifid(~one), .idex(one),  .cur(one),  .jalr(one),  .inst(one),  .bad(one));
        // illegal: inst_out -> mtval_data, if_id_pc_out -> pc_location
        fire(.ill(1), .inst(one),  .ifid(~one));
        fire(.ill(1), .inst(~one), .ifid(one));
        // misaligned load: bad_address -> mtval_data, id_ex_pc_out -> pc_location
        fire(.ml(1), .bad(one),  .idex(one));
        fire(.ml(1), .bad(~one), .idex(~one));
    end
`TH_SEQ_END

// ---- pc_toggle_seq (test 34): id_ex / current_pc / jalr / if_id incl. bits [1:0] ----
`TH_SEQ_BEGIN(TrapHandler_pc_toggle_seq)
    for (int b = 0; b < 32; b++) begin
        logic [31:0] one = 32'd1 << b;
        fire(.ml(1),  .idex(one),  .ifid(~one), .cur(~one));   // pc_location = id_ex
        fire(.ml(1),  .idex(~one), .ifid(one),  .cur(one));
        fire(.ill(1), .ifid(one),  .idex(~one), .cur(~one));   // pc_location = if_id
        fire(.ill(1), .ifid(~one), .idex(one),  .cur(one));
        fire(.iaf(1), .cur(one),   .idex(~one), .ifid(~one));  // pc_location & mtval = current_pc
        fire(.iaf(1), .cur(~one),  .idex(one),  .ifid(one));
        fire(.iam(1), .jalr(one));                             // mtval = jalr_pc
        fire(.iam(1), .jalr(~one));
        fire(.eb(1),  .ifid(one));                             // ebreak mtval = if_id_pc_out
        fire(.eb(1),  .ifid(~one));
    end
`TH_SEQ_END

// ---- zero_pc_seq (test 33): the PC that gets selected is 0 ----
`TH_SEQ_BEGIN(TrapHandler_zero_pc_seq)
    for (int v = 0; v < 12; v++) begin
        fire_v(12'd1 << v, .ifid(0), .idex(0), .cur(0));
        fire_v(12'd1 << v, .ifid(0), .idex(0), .cur(0), .jalr(0), .inst(0), .bad(0));
    end
`TH_SEQ_END

// ============================================================
// NEW sequences
// ============================================================

// ---- test 12: global_mie = 0 masks all interrupts ----
`TH_SEQ_BEGIN(TrapHandler_global_irq_mask_seq)
    for (int c = 1; c < 8; c++)
        for (int m = 0; m < 9; m++)
            fire(.ext(c[0]), .tmr(c[1]), .sw(c[2]), .gmie(0), .mie(mie_val(m)));
    // masked interrupt + exception: exception must win
    fire(.ill(1), .ext(1), .gmie(0));
    fire(.eb(1),  .tmr(1), .gmie(0));
    fire(.iaf(1), .sw(1),  .gmie(0));
`TH_SEQ_END

// ---- test 13: each interrupt with ITS OWN enable cleared ----
`TH_SEQ_BEGIN(TrapHandler_individual_irq_mask_seq)
    logic [31:0] own [3];
    own[0] = `MEIE; own[1] = `MTIE; own[2] = `MSIE;
    for (int s = 0; s < 3; s++) begin
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(`MIE & ~own[s]));
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(32'd0));
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(32'hFFFF_FFFF & ~own[s]));
        // all three requested, only the other two enabled -> own one never wins
        fire(.ext(1), .tmr(1), .sw(1), .gmie(1), .mie(`MIE & ~own[s]));
        // all three requested, ONLY this one enabled -> it wins
        fire(.ext(1), .tmr(1), .sw(1), .gmie(1), .mie(own[s]));
    end
`TH_SEQ_END

// ---- test 14: request asserted with unrelated enable bits set ----
`TH_SEQ_BEGIN(TrapHandler_wrong_irq_enable_seq)
    logic [31:0] own [3];
    own[0] = `MEIE; own[1] = `MTIE; own[2] = `MSIE;
    for (int s = 0; s < 3; s++) begin
        logic [31:0] o1 = own[(s + 1) % 3];
        logic [31:0] o2 = own[(s + 2) % 3];
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(o1));
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(o2));
        fire(.ext(s == 0), .tmr(s == 1), .sw(s == 2), .gmie(1), .mie(o1 | o2));
    end
`TH_SEQ_END

// ---- test 15: all request combos x all mie values x gmie ----
`TH_SEQ_BEGIN(TrapHandler_irq_enable_cross_seq)
    for (int c = 0; c < 8; c++) irq_sweep(c[2:0]);
`TH_SEQ_END

// ---- tests 16-19: interrupt priority ----
`TH_SEQ_BEGIN(TrapHandler_ext_timer_prio_seq)
    irq_sweep(3'b011);
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ext_sw_prio_seq)
    irq_sweep(3'b101);
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_timer_sw_prio_seq)
    irq_sweep(3'b110);
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_all_irq_prio_seq)
    irq_sweep(3'b111);
`TH_SEQ_END

// ---- test 20: every exception x every request combo, enabled and masked ----
`TH_SEQ_BEGIN(TrapHandler_irq_exc_prio_seq)
    for (int e = 0; e < 9; e++)
        for (int c = 1; c < 8; c++)
            for (int en = 0; en < 2; en++)
                fire_v((12'd1 << e) | (12'(c) << 9), .gmie(en != 0), .mie(`MIE));
`TH_SEQ_END

// ---- tests 21-26: exception priority ----
`TH_SEQ_BEGIN(TrapHandler_iaf_prio_seq)            // 21
    for (int k = 1; k < 9; k++) fire_v(12'd1 | (12'd1 << k));
    fire_v(12'h1FF);
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_illegal_prio_seq)        // 22
    for (int k = 2; k < 9; k++) fire_v(12'd2 | (12'd1 << k));
    fire_v(12'h1FE);
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ls_misaligned_prio_seq)  // 23
    fire_v(12'h00C);          // ml + ms
    fire_v(12'h01C);          // ml + ms + lf
    fire_v(12'h02C);          // ml + ms + sf
    fire_v(12'h008);          // ms alone
    fire_v(12'h018);          // ms + lf
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ls_fault_prio_seq)       // 24
    fire_v(12'h030);          // lf + sf
    fire_v(12'h070);          // lf + sf + iam
    fire_v(12'h0F0);          // lf + sf + iam + ecall
    fire_v(12'h020);          // sf alone
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_ecall_ebreak_prio_seq)   // 25
    fire_v(12'h180);          // ecall + ebreak
    fire_v(12'h1C0);          // iam + ecall + ebreak
    fire_v(12'h100);          // ebreak alone
`TH_SEQ_END

`TH_SEQ_BEGIN(TrapHandler_all_exception_prio_seq)  // 26: all 512 exception subsets
    for (int v = 0; v < 512; v++) fire_v(12'(v));
`TH_SEQ_END

// ---- tests 27-32: sweeps (mode selects the emphasis) ----
//  0 pc select   1 mtval   2 distinct values   3 trap codes
//  4 ie_trap     5 consistency (accept/reject)
class TrapHandler_sweep_seq extends TrapHandler_dir_seq;
    `uvm_object_utils(TrapHandler_sweep_seq)
    int mode = 0;
    function new(string name = "TrapHandler_sweep_seq"); super.new(name); endfunction

    virtual task body();
        case (mode)
        0: begin
            for (int v = 0; v < 12; v++) fire_v(12'd1 << v);
            for (int v = 0; v < 12; v++)       // rotated values: catches swapped PC selects
                fire_v(12'd1 << v, .ifid(`TH_IDEX_PC), .idex(`TH_CUR_PC), .cur(`TH_IFID_PC));
        end
        1: begin
            for (int v = 0; v < 12; v++)
                for (int r = 0; r < 8; r++)
                    if (r == 0)
                        fire_v(12'd1 << v, .ifid(0), .idex(0), .cur(0), .jalr(0), .inst(0), .bad(0));
                    else
                        fire_v(12'd1 << v, .ifid($urandom), .idex($urandom), .cur($urandom),
                               .jalr($urandom), .inst($urandom), .bad($urandom));
        end
        2: begin
            for (int v = 0; v < 12; v++)
                for (int p = 0; p < 4; p++)
                    fire_v(12'd1 << v,
                           .ifid(32'h1000_0004 | (p << 8)), .idex(32'h2000_0008 | (p << 8)),
                           .cur (32'h3000_000C | (p << 8)), .jalr(32'h4000_0003 | (p << 8)),
                           .inst(32'h5000_0000 | p),        .bad (32'h6000_0001 | (p << 8)));
        end
        3: begin
            for (int v = 0; v < 12; v++) begin
                fire_v(12'd1 << v);
                fire_v(12'd1 << v, .gmie(0), .mie(0));          // exceptions ignore the mask
                if (v >= 9) fire_v(12'd1 << v, .mie(mie_val(v - 8)));   // only own enable bit
            end
        end
        4: begin
            for (int v = 0; v < 12; v++) begin
                fire_v(12'd1 << v);
                fire_v(12'd1 << v, .gmie(0));
                fire_v(12'd1 << v, .mie(0));
            end
            fire_v(12'd0);
            fire_v(12'd0, .gmie(0));
            fire_v(12'd0, .mie(0));
        end
        5: begin
            for (int v = 0; v < 12; v++)
                for (int g = 0; g < 2; g++)
                    for (int m = 0; m < 9; m++)
                        fire_v(12'd1 << v, .gmie(g != 0), .mie(mie_val(m)));
        end
        default: `uvm_fatal("SEQ", "bad sweep mode")
        endcase
    endtask
endclass : TrapHandler_sweep_seq

// ---- test 33: boundary values (0 / max) on every wide input ----
`TH_SEQ_BEGIN(TrapHandler_boundary_seq)
    logic [31:0] pcv [4];
    logic [31:0] dv  [4];
    pcv = '{32'h0000_0000, 32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'h0000_0004};
    dv  = '{32'h0000_0000, 32'hFFFF_FFFF, 32'h8000_0000, 32'h7FFF_FFFF};
    for (int v = 0; v < 12; v++)
        for (int p = 0; p < 4; p++)
            for (int q = 0; q < 4; q++)
                fire_v(12'd1 << v, .ifid(pcv[p]), .idex(pcv[p]), .cur(pcv[p]),
                       .jalr(dv[q]), .inst(dv[q]), .bad(dv[q]));
    for (int v = 0; v < 12; v++) begin
        fire_v(12'd1 << v, .mie(32'hFFFF_FFFF));
        fire_v(12'd1 << v, .mie(32'h0000_0000));
    end
`TH_SEQ_END

// ---- test 35: randomized combinations (mix of one-hot, multi-source, wide mie_bits) ----
class TrapHandler_random_combo_seq extends TrapHandler_dir_seq;
    `uvm_object_utils(TrapHandler_random_combo_seq)
    int unsigned num_transactions = `TH_MAX_TXNS;
    function new(string name = "TrapHandler_random_combo_seq"); super.new(name); endfunction

    virtual task body();
        repeat (num_transactions) begin
            TrapHandler_seq_item item = TrapHandler_seq_item::type_id::create("item");
            int unsigned mode = $urandom_range(0, 3);        // 0,1 one-hot   2,3 multi-source
            item.toggle_mode = ($urandom_range(0, 7) == 0);  // 1/8: wide mie_bits, unaligned PCs
            if (mode >= 2) item.c_one_hot_exception.constraint_mode(0);
            start_item(item);
            if (!item.randomize() with {
                if (mode >= 2) {
                    illegal_inst                 dist {0 := 75, 1 := 25};
                    misalign_load                dist {0 := 75, 1 := 25};
                    misalign_store               dist {0 := 75, 1 := 25};
                    load_fault                   dist {0 := 75, 1 := 25};
                    store_fault                  dist {0 := 75, 1 := 25};
                    instruction_access_fault     dist {0 := 75, 1 := 25};
                    ecall                        dist {0 := 75, 1 := 25};
                    ebreak                       dist {0 := 75, 1 := 25};
                    instruction_address_misalign dist {0 := 75, 1 := 25};
                    irq_external                 dist {0 := 60, 1 := 40};
                    irq_timer                    dist {0 := 60, 1 := 40};
                    irq_software                 dist {0 := 60, 1 := 40};
                }
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass : TrapHandler_random_combo_seq
