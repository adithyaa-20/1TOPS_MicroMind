`ifndef EXTEND_UNIT_SEQUENCES_SV
`define EXTEND_UNIT_SEQUENCES_SV

// ============================================================
// FILE    : extend_unit_sequences.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : All stimulus sequences for the extend_unit block
//
//   extend_unit_rand_seq     — TC-R01 : 2000 fully random txns
//   extend_unit_directed_seq — TC-D01 to TC-D10, TC-CC01 to TC-CC07
//   extend_unit_type_seq     — TC-R02 : 500 txns per type
//   extend_unit_weighted_seq — TC-CR01: weighted imm_src dist
//   extend_unit_signbit_seq  — TC-CR02: alternating sign bit stress
//   extend_unit_switch_seq   — TC-CR03: back-to-back encoding switch
//   extend_unit_undef_seq    — TC-E01 : undefined imm_src=111
//   extend_unit_rapid_seq    — TC-ST01: rapid encoding switch 5000 cycles
//   extend_unit_longrun_seq  — TC-ST02: single encoding long run 10000
//   extend_unit_altsign_seq  — TC-ST03: alternating sign stress 2000
// ============================================================

`include "riscv_pkg.sv"
import riscv_pkg::*;

// ============================================================
// 1. RANDOM SEQUENCE — TC-R01
//    2000 fully random transactions
// ============================================================
class extend_unit_rand_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_rand_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_rand_seq");
        super.new(name);
        num_txns = 2000;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize())
                `uvm_fatal("EXT_RAND_SEQ", "Randomization failed")
            finish_item(tx);
        end
        `uvm_info("EXT_RAND_SEQ",
            $sformatf("Rand sequence done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_rand_seq


// ============================================================
// 2. DIRECTED CORNER-CASE SEQUENCE
//    TC-D01 to TC-D10 and TC-CC01 to TC-CC07
// ============================================================
class extend_unit_directed_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_directed_seq)

    function new(string name = "extend_unit_directed_seq");
        super.new(name);
    endfunction

    task send_fixed(bit [2:0] src, bit [31:7] imm_val);
        extend_unit_seq_item tx;
        tx = extend_unit_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
                imm_src == src;
                imm     == imm_val;
            })
            `uvm_fatal("EXT_DIR_SEQ", "Fixed randomization failed")
        finish_item(tx);
    endtask

    virtual task body();

        // ── TC-D01: I-Type positive ───────────────────────────
        send_fixed(`I_TYPE, 25'h0FFF80);    // imm[31]=0, imm[31:20]=12'h7FF -> +2047

        // ── TC-D02: I-Type negative ───────────────────────────
        send_fixed(`I_TYPE, 25'h1FFFFFF);   // imm[31]=1, imm[31:20]=12'hFFF -> 0xFFFFFFFF

        // ── TC-D03: S-Type positive ───────────────────────────
        send_fixed(`S_TYPE, 25'h0AAAAAA);   // imm[31]=0, upper 20=0

        // ── TC-D04: S-Type negative ───────────────────────────
        send_fixed(`S_TYPE, 25'h1555555);   // imm[31]=1, upper 20=all 1s

        // ── TC-D05: B-Type LSB check ──────────────────────────
        send_fixed(`B_TYPE, 25'h1FFFFFF);   // imm_ex[0] must be 0
        send_fixed(`B_TYPE, 25'h0000080);   // imm[7]=1, imm_ex[0] still 0

        // ── TC-D06: U-Type LUI ───────────────────────────────
        send_fixed(`U_LUI,  25'h1ABCDE0);   // imm_ex=0xABCDE000, lower 12=0

        // ── TC-D07: U-Type AUIPC ─────────────────────────────
        send_fixed(`U_AUIPC, 25'h1234500);  // imm_ex=0x12345000

        // ── TC-D08: J-Type positive ───────────────────────────
        send_fixed(`J_TYPE, 25'h0FFFFE0);   // imm[31]=0, imm_ex[0]=0

        // ── TC-D09: J-Type negative ───────────────────────────
        send_fixed(`J_TYPE, 25'h1FFFFFF);   // imm[31]=1, imm_ex[31:20] all 1s

        // ── TC-D10: I-Type JALR same as I-Type ───────────────
        send_fixed(`I_JALR, 25'h0FFF80);    // same imm as TC-D01, same result
        send_fixed(`I_JALR, 25'h1FFFFFF);   // same imm as TC-D02, same result

        // ── TC-CC01: All zeros imm — all imm_src types ────────
        send_fixed(`I_TYPE,  25'h0000000);
        send_fixed(`S_TYPE,  25'h0000000);
        send_fixed(`B_TYPE,  25'h0000000);
        send_fixed(`U_LUI,   25'h0000000);
        send_fixed(`U_AUIPC, 25'h0000000);
        send_fixed(`J_TYPE,  25'h0000000);
        send_fixed(`I_JALR,  25'h0000000);

        // ── TC-CC02: All ones imm — all imm_src types ─────────
        send_fixed(`I_TYPE,  25'h1FFFFFF);
        send_fixed(`S_TYPE,  25'h1FFFFFF);
        send_fixed(`B_TYPE,  25'h1FFFFFF);
        send_fixed(`U_LUI,   25'h1FFFFFF);
        send_fixed(`U_AUIPC, 25'h1FFFFFF);
        send_fixed(`J_TYPE,  25'h1FFFFFF);
        send_fixed(`I_JALR,  25'h1FFFFFF);

        // ── TC-CC03: Max positive I-Type ─────────────────────
        send_fixed(`I_TYPE, 25'h0FFE00);    // imm[31]=0, imm[30:20]=11'h7FF -> +2047

        // ── TC-CC04: Max negative I-Type ─────────────────────
        send_fixed(`I_TYPE, 25'h1800000);   // imm[31]=1, imm[30:20]=0 -> 0xFFFFF800

        // ── TC-CC05: B-Type LSB always 0 — many patterns ─────
        send_fixed(`B_TYPE, 25'h0AAAAAA);
        send_fixed(`B_TYPE, 25'h1555555);
        send_fixed(`B_TYPE, 25'h0000080);
        send_fixed(`B_TYPE, 25'h1FFFFF0);

        // ── TC-CC06: J-Type LSB always 0 — many patterns ─────
        send_fixed(`J_TYPE, 25'h0AAAAAA);
        send_fixed(`J_TYPE, 25'h1555555);
        send_fixed(`J_TYPE, 25'h0000000);
        send_fixed(`J_TYPE, 25'h1FFFFF0);

        // ── TC-CC07: LUI vs AUIPC same result ────────────────
        send_fixed(`U_LUI,   25'h1ABCDE0);
        send_fixed(`U_AUIPC, 25'h1ABCDE0);  // must match LUI result

        `uvm_info("EXT_DIR_SEQ", "Directed + corner-case sequence done", UVM_LOW)
    endtask

endclass : extend_unit_directed_seq


// ============================================================
// 3. PER-TYPE EXHAUSTIVE SWEEP — TC-R02
//    500 random txns per type = 3500 total
// ============================================================
class extend_unit_type_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_type_seq)

    int unsigned txns_per_type;

    function new(string name = "extend_unit_type_seq");
        super.new(name);
        txns_per_type = 500;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        bit [2:0] all_types[7] = '{
            `I_TYPE, `S_TYPE, `B_TYPE,
            `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR
        };

        foreach (all_types[i]) begin
            `uvm_info("EXT_TYPE_SEQ",
                $sformatf("Sweeping imm_src=%3b (%0d txns)",
                          all_types[i], txns_per_type), UVM_LOW)
            repeat (txns_per_type) begin
                tx = extend_unit_seq_item::type_id::create("tx");
                start_item(tx);
                if (!tx.randomize() with { imm_src == all_types[i]; })
                    `uvm_fatal("EXT_TYPE_SEQ", "Type-locked randomization failed")
                finish_item(tx);
            end
        end
        `uvm_info("EXT_TYPE_SEQ",
            $sformatf("Per-type sweep done: 7 x %0d = %0d transactions",
                      txns_per_type, 7*txns_per_type), UVM_LOW)
    endtask

endclass : extend_unit_type_seq


// ============================================================
// 4. WEIGHTED IMM_SRC DISTRIBUTION — TC-CR01
//    1000 transactions with weighted imm_src distribution
// ============================================================
class extend_unit_weighted_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_weighted_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_weighted_seq");
        super.new(name);
        num_txns = 1000;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm_src dist {
                    `I_TYPE  := 30,
                    `S_TYPE  := 15,
                    `B_TYPE  := 15,
                    `U_LUI   := 10,
                    `U_AUIPC := 10,
                    `J_TYPE  := 10,
                    `I_JALR  := 10
                };
            })
                `uvm_fatal("EXT_WEIGHTED_SEQ", "Weighted randomization failed")
            finish_item(tx);
        end
        `uvm_info("EXT_WEIGHTED_SEQ",
            $sformatf("Weighted sequence done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_weighted_seq


// ============================================================
// 5. SIGN BIT STRESS — TC-CR02
//    500 transactions alternating imm[31] between 0 and 1
// ============================================================
class extend_unit_signbit_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_signbit_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_signbit_seq");
        super.new(name);
        num_txns = 500;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        bit sign = 0;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm[31] == sign;
            })
                `uvm_fatal("EXT_SIGN_SEQ", "Sign bit randomization failed")
            finish_item(tx);
            sign = ~sign;   // alternate 0 and 1 every transaction
        end
        `uvm_info("EXT_SIGN_SEQ",
            $sformatf("Sign bit stress done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_signbit_seq


// ============================================================
// 6. BACK-TO-BACK ENCODING SWITCH — TC-CR03
//    700 transactions cycling through all 7 types every cycle
// ============================================================
class extend_unit_switch_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_switch_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_switch_seq");
        super.new(name);
        num_txns = 700;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        bit [2:0] all_types[7] = '{
            `I_TYPE, `S_TYPE, `B_TYPE,
            `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR
        };
        int idx = 0;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm_src == all_types[idx % 7];
            })
                `uvm_fatal("EXT_SWITCH_SEQ", "Switch randomization failed")
            finish_item(tx);
            idx++;
        end
        `uvm_info("EXT_SWITCH_SEQ",
            $sformatf("Back-to-back switch done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_switch_seq


// ============================================================
// 7. UNDEFINED IMM_SRC — TC-E01
//    100 transactions with imm_src=3'b111 (undefined)
//    Expected: imm_ex = 32'bx
// ============================================================
class extend_unit_undef_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_undef_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_undef_seq");
        super.new(name);
        num_txns = 100;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
	    tx.c_valid_imm_src.constraint_mode(0);
            // Disable valid constraint and force undefined imm_src
            if (!tx.randomize() with {
                imm_src == `IMM_UNDEF;
            })
                `uvm_fatal("EXT_UNDEF_SEQ", "Undef randomization failed")
            finish_item(tx);
        end
        `uvm_info("EXT_UNDEF_SEQ",
            $sformatf("Undefined imm_src sequence done: %0d transactions",
                      num_txns), UVM_LOW)
    endtask

endclass : extend_unit_undef_seq


// ============================================================
// 8. RAPID ENCODING SWITCH — TC-ST01
//    5000 cycles cycling through all 7 types with random imm
// ============================================================
class extend_unit_rapid_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_rapid_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_rapid_seq");
        super.new(name);
        num_txns = 5000;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        bit [2:0] all_types[7] = '{
            `I_TYPE, `S_TYPE, `B_TYPE,
            `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR
        };
        int idx = 0;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm_src == all_types[idx % 7];
            })
                `uvm_fatal("EXT_RAPID_SEQ", "Rapid randomization failed")
            finish_item(tx);
            idx++;
        end
        `uvm_info("EXT_RAPID_SEQ",
            $sformatf("Rapid encoding switch done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_rapid_seq


// ============================================================
// 9. SINGLE ENCODING LONG RUN — TC-ST02
//    10000 transactions with imm_src fixed to I_TYPE
// ============================================================
class extend_unit_longrun_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_longrun_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_longrun_seq");
        super.new(name);
        num_txns = 10000;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm_src == `I_TYPE;
            })
                `uvm_fatal("EXT_LONGRUN_SEQ", "Long run randomization failed")
            finish_item(tx);
        end
        `uvm_info("EXT_LONGRUN_SEQ",
            $sformatf("Long run done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_longrun_seq


// ============================================================
// 10. ALTERNATING SIGN STRESS — TC-ST03
//     2000 transactions with imm[31] toggling every iteration
// ============================================================
class extend_unit_altsign_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_altsign_seq)

    int unsigned num_txns;

    function new(string name = "extend_unit_altsign_seq");
        super.new(name);
        num_txns = 2000;
    endfunction

    virtual task body();
        extend_unit_seq_item tx;
        bit sign = 0;
        repeat (num_txns) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                imm[31] == sign;
            })
                `uvm_fatal("EXT_ALTSIGN_SEQ", "Alt sign randomization failed")
            finish_item(tx);
            sign = ~sign;
        end
        `uvm_info("EXT_ALTSIGN_SEQ",
            $sformatf("Alternating sign stress done: %0d transactions", num_txns),
            UVM_LOW)
    endtask

endclass : extend_unit_altsign_seq
// =============================================================
// 11. EXTREME CROSS SEQUENCE — TC-D11
//     12 directed txns to hit cx_type_extreme missing bins
// =============================================================
class extend_unit_extreme_cross_seq extends riscv_base_sequence #(extend_unit_seq_item);

    `uvm_object_utils(extend_unit_extreme_cross_seq)

    function new(string name = "extend_unit_extreme_cross_seq");
        super.new(name);
    endfunction

    task send_extreme(bit [2:0] src, bit [31:7] imm_val);
        extend_unit_seq_item tx;
        tx = extend_unit_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_sign_dist.constraint_mode(0);
        if (!tx.randomize() with {
                imm_src == src;
                imm     == imm_val;
            })
            `uvm_fatal("EXT_EXT_SEQ", "Extreme cross randomization failed")
        finish_item(tx);
    endtask

    virtual task body();

        // max_pos_i (25'h0FFE00) x 6 missing types
        send_extreme(`I_JALR,  25'h0FFE00);
        send_extreme(`J_TYPE,  25'h0FFE00);
        send_extreme(`U_AUIPC, 25'h0FFE00);
        send_extreme(`U_LUI,   25'h0FFE00);
        send_extreme(`B_TYPE,  25'h0FFE00);
        send_extreme(`S_TYPE,  25'h0FFE00);

        // max_neg_i (25'h1800000) x 6 missing types
        send_extreme(`I_JALR,  25'h1800000);
        send_extreme(`J_TYPE,  25'h1800000);
        send_extreme(`U_AUIPC, 25'h1800000);
        send_extreme(`U_LUI,   25'h1800000);
        send_extreme(`B_TYPE,  25'h1800000);
        send_extreme(`S_TYPE,  25'h1800000);

        `uvm_info("EXT_EXT_SEQ", "Extreme cross sequence done: 12 transactions", UVM_LOW)
    endtask

endclass : extend_unit_extreme_cross_seq

// ===================== ADDED SEQUENCES =====================

class extend_unit_dir_seq extends riscv_base_sequence #(extend_unit_seq_item);
    `uvm_object_utils(extend_unit_dir_seq)
    int unsigned n_sent;

    function new(string name = "extend_unit_dir_seq");
        super.new(name);
    endfunction

    // fixed imm_src (any 3-bit value, incl. 111) and fixed imm[31:7]
    task send(bit [2:0] src, bit [31:7] imm_val);
        extend_unit_seq_item tx;
        tx = extend_unit_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_valid_imm_src.constraint_mode(0);
        tx.c_sign_dist.constraint_mode(0);
        if (!tx.randomize() with { imm_src == src; imm == imm_val; })
            `uvm_fatal("EXT_ADD_SEQ", "Randomization failed")
        finish_item(tx);
        n_sent++;
    endtask

    task post_body();
        `uvm_info("SEQ_CNT", $sformatf("%s: %0d items", get_type_name(), n_sent), UVM_LOW)
    endtask
endclass

// 1. single 1 on each of the 25 imm bits, all 7 types (175 items)
class extend_unit_walk1_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_walk1_seq)
    function new(string name = "extend_unit_walk1_seq"); super.new(name); endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = 32'h1 << i;
                send(types[t], v[31:7]);
            end
    endtask
endclass

// 2. single 0 on each of the 25 imm bits, all 7 types (175 items)
class extend_unit_walk0_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_walk0_seq)
    function new(string name = "extend_unit_walk0_seq"); super.new(name); endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = ~(32'h1 << i);
                send(types[t], v[31:7]);
            end
    endtask
endclass

// 3. unused immediate bits vary, used bits fixed: output must not change (112 items)
class extend_unit_dontcare_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_dontcare_seq)
    function new(string name = "extend_unit_dontcare_seq"); super.new(name); endfunction
    function bit [31:0] used_mask(bit [2:0] t);
        case (t)
            `I_TYPE, `I_JALR: return 32'hFFF0_0000;
            `S_TYPE, `B_TYPE: return 32'hFE00_0F80;
            default:          return 32'hFFFF_F000;   // LUI, AUIPC, JAL
        endcase
    endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            repeat (2) begin
                bit [31:0] base = $urandom;
                repeat (8) begin
                    bit [31:0] v = (base & used_mask(types[t])) | ($urandom & ~used_mask(types[t]));
                    send(types[t], v[31:7]);
                end
            end
    endtask
endclass

// 4. 40 immediates x all 8 imm_src values (320 items)
class extend_unit_srcsweep_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_srcsweep_seq)
    function new(string name = "extend_unit_srcsweep_seq"); super.new(name); endfunction
    task body();
        bit [31:7] imms[40];
        bit [31:0] r;
        foreach (imms[i]) begin
            case (i)
                0: imms[i] = 25'h0000000;
                1: imms[i] = 25'h1FFFFFF;
                2: imms[i] = 25'h1000000;
                3: imms[i] = 25'h0FFFFFF;
                4: imms[i] = 25'h1555555;
                5: imms[i] = 25'h0AAAAAA;
                default: begin r = $urandom; imms[i] = r[31:7]; end
            endcase
        end
        foreach (imms[i])
            for (int s = 0; s < 8; s++) begin
                bit [2:0] sv = s;
                send(sv, imms[i]);
            end
    endtask
endclass

// 5. all 64 imm_src -> imm_src transitions, incl. 111 (128 items)
class extend_unit_srcpair_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_srcpair_seq)
    function new(string name = "extend_unit_srcpair_seq"); super.new(name); endfunction
    task body();
        for (int a = 0; a < 8; a++)
            for (int b = 0; b < 8; b++) begin
                bit [2:0]  sa = a;
                bit [2:0]  sb = b;
                bit [31:0] v1 = $urandom;
                bit [31:0] v2 = $urandom;
                send(sa, v1[31:7]);
                send(sb, v2[31:7]);
            end
    endtask
endclass

// 6. boundary immediates x all 7 types (56 items)
class extend_unit_boundary_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_boundary_seq)
    function new(string name = "extend_unit_boundary_seq"); super.new(name); endfunction
    task body();
        bit [2:0]  types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        bit [31:7] imms[8]  = '{25'h0000000, 25'h1FFFFFF, 25'h1000000, 25'h0FFFFFF,
                                25'h0000001, 25'h0800000, 25'h1AAAAAA, 25'h0555555};
        foreach (types[t])
            foreach (imms[i]) send(types[t], imms[i]);
    endtask
endclass

// 7. imm_src = 111: output must be 0 (27 items)
class extend_unit_undefzero_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_undefzero_seq)
    function new(string name = "extend_unit_undefzero_seq"); super.new(name); endfunction
    task body();
        for (int i = 7; i <= 31; i++) begin
            bit [31:0] v = 32'h1 << i;
            send(`IMM_UNDEF, v[31:7]);
        end
        send(`IMM_UNDEF, 25'h0000000);
        send(`IMM_UNDEF, 25'h1FFFFFF);
    endtask
endclass

// 8. 1000 random items with imm_src uniform over all 8 values
class extend_unit_randundef_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_randundef_seq)
    function new(string name = "extend_unit_randundef_seq"); super.new(name); endfunction
    task body();
        extend_unit_seq_item tx;
        repeat (1000) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_valid_imm_src.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("EXT_ADD_SEQ", "Randomization failed")
            finish_item(tx);
            n_sent++;
        end
    endtask
endclass

`endif // EXTEND_UNIT_SEQUENCES_SV
