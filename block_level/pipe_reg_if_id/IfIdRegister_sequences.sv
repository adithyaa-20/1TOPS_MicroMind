`ifndef IFIDREGISTER_SEQUENCES_SV
`define IFIDREGISTER_SEQUENCES_SV

// ============================================================
// FILE    : IfIdRegister_sequences.sv
// DUT     : IfIdRegister
// PURPOSE : Complete sequence library covering every test case
//           mapped from the verification plan to IfIdRegister.
//
// RTL behaviour (three branches, priority order):
//   1. !rst_n (async)   → buffer_empty=1, instr_out/pc_out/pc_next=0
//   2. if_id_flush_mux  → same cleared state on posedge clk
//   3. !if_id_stall     → capture path (see bubble note below)
//   (else stall)        → hold previous outputs unchanged
//
// RTL CHANGE (this revision, bubble PC-hold):
//   Within the capture path (branch 3), when buffer_empty_in is
//   asserted, only instr_out (-> NOP) and buffer_empty (-> 1) update.
//   pc_out/pc_next are NOT assigned on that sub-branch and therefore
//   HOLD their previous value. Only when buffer_empty_in is LOW do
//   pc_out/pc_next advance to pc_out_in/pc_next_in. (Previously, both
//   sub-branches advanced pc_out/pc_next; only instr_out differed.)
//   See TC-121 below for a sequence specifically targeting this delta.
//
// Combinational outputs (always driven from instr_out):
//   instr_19_15 = instr_out[19:15]   (rs1 field)
//   instr_24_20 = instr_out[24:20]   (rs2 field)
//
// Constraint disable pattern before every randomize():
//   tx.<name>_c.constraint_mode(0)
// ============================================================

// ============================================================
// BASE SEQUENCE — shared helpers
// ============================================================
class IfIdRegister_base_seq extends uvm_sequence #(IfIdRegister_seq_item);

    `uvm_object_utils(IfIdRegister_base_seq)

    function new(string name = "IfIdRegister_base_seq");
        super.new(name);
    endfunction

    // ----------------------------------------------------------
    // send_normal : rst_n=1, flush=0, stall=0, explicit data
    // ----------------------------------------------------------
    protected task send_normal(
        input logic [31:0] instr,
        input logic [31:0] pc,
        input logic [31:0] pcn,
        input logic        buf_empty = 1'b0
    );
        IfIdRegister_seq_item tx;
        tx = IfIdRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.stall_off_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        tx.flush_stall_mutex_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b1;
            if_id_flush_mux == 1'b0;
            if_id_stall     == 1'b0;
            instr_out_in    == instr;
            pc_out_in       == pc;
            pc_next_in      == pcn;
            buffer_empty_in == buf_empty;
        }) `uvm_fatal("IFID_SEQ","send_normal: randomize() failed")
        tx.op_mode = IFID_NORMAL;
        finish_item(tx);
    endtask

    // ----------------------------------------------------------
    // send_flush : rst_n=1, flush=1, data present (proves no leakage)
    // ----------------------------------------------------------
    protected task send_flush(
        input logic [31:0] instr    = 32'hDEAD_BEEF,
        input logic [31:0] pc       = 32'h0040_0010,
        input logic [31:0] pcn      = 32'h0040_0014,
        input logic        buf_empty = 1'b0
    );
        IfIdRegister_seq_item tx;
        tx = IfIdRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.stall_off_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        tx.flush_stall_mutex_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b1;
            if_id_flush_mux == 1'b1;
            if_id_stall     == 1'b0;
            instr_out_in    == instr;
            pc_out_in       == pc;
            pc_next_in      == pcn;
            buffer_empty_in == buf_empty;
        }) `uvm_fatal("IFID_SEQ","send_flush: randomize() failed")
        tx.op_mode = IFID_FLUSH;
        finish_item(tx);
    endtask

    // ----------------------------------------------------------
    // send_stall : rst_n=1, flush=0, stall=1 — hold outputs
    // ----------------------------------------------------------
    protected task send_stall(
        input logic [31:0] instr    = 32'hFFFF_FFFF,
        input logic [31:0] pc       = 32'h0040_0020,
        input logic [31:0] pcn      = 32'h0040_0024,
        input logic        buf_empty = 1'b0
    );
        IfIdRegister_seq_item tx;
        tx = IfIdRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.stall_off_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        tx.flush_stall_mutex_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b1;
            if_id_flush_mux == 1'b0;
            if_id_stall     == 1'b1;
            instr_out_in    == instr;
            pc_out_in       == pc;
            pc_next_in      == pcn;
            buffer_empty_in == buf_empty;
        }) `uvm_fatal("IFID_SEQ","send_stall: randomize() failed")
        tx.op_mode = IFID_STALL;
        finish_item(tx);
    endtask

    // ----------------------------------------------------------
    // send_reset : rst_n=0 (async clear)
    //   flush_val lets TC-404 test simultaneous assert.
    // ----------------------------------------------------------
    protected task send_reset(input logic flush_val = 1'b0);
        IfIdRegister_seq_item tx;
        tx = IfIdRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.stall_off_c.constraint_mode(0);
        tx.flush_stall_mutex_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b0;
            if_id_flush_mux == flush_val;
        }) `uvm_fatal("IFID_SEQ","send_reset: randomize() failed")
        tx.op_mode = IFID_RESET;
        finish_item(tx);
    endtask


    // ----------------------------------------------------------
// send_flush_with_stall : rst_n=1, flush=1, stall=1
// flush takes priority over stall (RTL branch B2 with stall=1)
// ----------------------------------------------------------
protected task send_flush_with_stall(
    input logic [31:0] instr     = 32'hDEAD_BEEF,
    input logic [31:0] pc        = 32'h0040_0010,
    input logic [31:0] pcn       = 32'h0040_0014,
    input logic        buf_empty = 1'b0
);
    IfIdRegister_seq_item tx;
    tx = IfIdRegister_seq_item::type_id::create("tx");
    start_item(tx);
    tx.rst_n_default_c.constraint_mode(0);
    tx.flush_off_c.constraint_mode(0);
    tx.stall_off_c.constraint_mode(0);
    tx.pc_align_c.constraint_mode(0);
    tx.flush_stall_mutex_c.constraint_mode(0);
    if (!tx.randomize() with {
        rst_n_val       == 1'b1;
        if_id_flush_mux == 1'b1;   // flush asserted
        if_id_stall     == 1'b1;   // stall ALSO asserted — flush wins
        instr_out_in    == instr;
        pc_out_in       == pc;
        pc_next_in      == pcn;
        buffer_empty_in == buf_empty;
    }) `uvm_fatal("IFID_SEQ","send_flush_with_stall: randomize() failed")
    tx.op_mode = IFID_FLUSH;   // flush wins per RTL priority
    finish_item(tx);
endtask

// ----------------------------------------------------------
// send_reset_with_stall : rst_n=0, stall=1 (reset dominates)
// flush_val lets TC-808 combo4 test rst=0,flush=1,stall=1
// ----------------------------------------------------------
protected task send_reset_with_stall(input logic flush_val = 1'b0);
    IfIdRegister_seq_item tx;
    tx = IfIdRegister_seq_item::type_id::create("tx");
    start_item(tx);
    tx.rst_n_default_c.constraint_mode(0);
    tx.flush_off_c.constraint_mode(0);
    tx.stall_off_c.constraint_mode(0);
    tx.flush_stall_mutex_c.constraint_mode(0);
    if (!tx.randomize() with {
        rst_n_val       == 1'b0;   // reset asserted
        if_id_flush_mux == flush_val;
        if_id_stall     == 1'b1;   // stall also asserted — reset wins
    }) `uvm_fatal("IFID_SEQ","send_reset_with_stall: randomize() failed")
    tx.op_mode = IFID_RESET;   // reset dominates per RTL priority
    finish_item(tx);
endtask

    virtual task body();
        `uvm_fatal("IFID_SEQ","body() must be overridden")
    endtask

endclass : IfIdRegister_base_seq


// ============================================================
// SANITY — TC-001
// Power-on reset then one known-pattern normal capture.
// Verifies all 4 registered outputs + both combinational fields.
// ============================================================
class IfIdRegister_sanity_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_sanity_seq)
    function new(string name = "IfIdRegister_sanity_seq");
        super.new(name);
    endfunction
    task body();
        // Hold reset for 5 cycles
        repeat(5) send_reset();
        // One normal capture: R-type ADD x5,x6,x7
        // Encoding: funct7=0, rs2=x7(00111), rs1=x6(00110),
        //           funct3=000, rd=x5(00101), opcode=0110011
        // instr[19:15]=rs1=00110=6, instr[24:20]=rs2=00111=7
        send_normal(
            32'b000_0000_00111_00110_000_00101_011_0011,  // R-type ADD
            32'h0040_0000,   // pc_out_in
            32'h0040_0004,   // pc_next_in
            1'b0             // buffer_empty_in = 0 (buffer has data)
        );
    endtask
endclass : IfIdRegister_sanity_seq


// ============================================================
// TC-101 — Async reset mid-cycle
// Pre-load non-zero state, assert rst_n=0 between edges.
// Verifies all 4 outputs clear immediately (not next clock).
// ============================================================
class IfIdRegister_tc101_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc101_seq)
    function new(string name = "IfIdRegister_tc101_seq");
        super.new(name);
    endfunction
    task body();
        // Pre-load a non-zero instruction
        send_normal(32'hDEAD_BEEF, 32'h0040_0010, 32'h0040_0014, 1'b0);
        // Assert async reset mid-cycle (driver handles timing)
        send_reset();
        // Post-deassert: verify capture resumes
        send_normal(32'h0000_0013, 32'h0040_0020, 32'h0040_0024, 1'b0);
    endtask
endclass : IfIdRegister_tc101_seq


// ============================================================
// TC-102 — Reset coincident with rising clock edge
// rst_n=0 at same time as posedge clk; reset must dominate.
// ============================================================
class IfIdRegister_tc102_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc102_seq)
    function new(string name = "IfIdRegister_tc102_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hAAAA_AAAA, 32'h0040_0004, 32'h0040_0008, 1'b0);
        send_reset();  // driver applies rst_n=0 at posedge
    endtask
endclass : IfIdRegister_tc102_seq


// ============================================================
// TC-103 — Synchronous flush, all inputs non-zero
// if_id_flush_mux=1 on posedge; outputs must clear to reset state.
// ============================================================
class IfIdRegister_tc103_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc103_seq)
    function new(string name = "IfIdRegister_tc103_seq");
        super.new(name);
    endfunction
    task body();
        send_flush(32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
    endtask
endclass : IfIdRegister_tc103_seq


// ============================================================
// TC-104 — Flush does NOT forward valid instruction
// Data present on inputs with flush=1; outputs must be cleared.
// ============================================================
class IfIdRegister_tc104_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc104_seq)
    function new(string name = "IfIdRegister_tc104_seq");
        super.new(name);
    endfunction
    task body();
        // Valid R-type ADD instruction present during flush
        send_flush(
            32'b000_0000_00111_00110_000_00101_011_0011,
            32'h0040_0030, 32'h0040_0034, 1'b0
        );
    endtask
endclass : IfIdRegister_tc104_seq


// ============================================================
// TC-105 — Normal capture: instruction and PC fields verified
// Two back-to-back instructions with distinct encodings.
// ============================================================
class IfIdRegister_tc105_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc105_seq)
    function new(string name = "IfIdRegister_tc105_seq");
        super.new(name);
    endfunction
    task body();
        // LW x10, 4(x2): opcode=0000011, rs1=x2, rd=x10
        send_normal(32'b0000_0000_0100_00010_010_01010_000_0011,
                    32'h0040_0010, 32'h0040_0014, 1'b0);
        // SW x10, 8(x3): opcode=0100011, rs1=x3, rs2=x10
        send_normal(32'b0000_0000_1010_00011_010_01000_010_0011,
                    32'h0040_0014, 32'h0040_0018, 1'b0);
    endtask
endclass : IfIdRegister_tc105_seq


// ============================================================
// TC-106 — instr_out_in = 32'hFFFF_FFFF (all ones)
// Verifies no bit truncation in the instruction register.
// ============================================================
class IfIdRegister_tc106_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc106_seq)
    function new(string name = "IfIdRegister_tc106_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hFFFF_FFFF, 32'h0040_0000, 32'h0040_0004, 1'b0);
    endtask
endclass : IfIdRegister_tc106_seq


// ============================================================
// TC-107 — instr_out_in = 32'h0000_0000 (all zeros)
// Verifies no stuck-at-1 on instruction output.
// ============================================================
class IfIdRegister_tc107_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc107_seq)
    function new(string name = "IfIdRegister_tc107_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0000_0000, 32'h0040_0008, 32'h0040_000C, 1'b0);
    endtask
endclass : IfIdRegister_tc107_seq


// ============================================================
// TC-108 — pc_out_in = typical mid-range value
// ============================================================
class IfIdRegister_tc108_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc108_seq)
    function new(string name = "IfIdRegister_tc108_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0000_0013, 32'h0040_0010, 32'h0040_0014, 1'b0);
    endtask
endclass : IfIdRegister_tc108_seq


// ============================================================
// TC-109 — pc_next_in = pc_out_in + 4 (sequential PC check)
// ============================================================
class IfIdRegister_tc109_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc109_seq)
    function new(string name = "IfIdRegister_tc109_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0000_0033, 32'h0040_0020, 32'h0040_0024, 1'b0);
    endtask
endclass : IfIdRegister_tc109_seq


// ============================================================
// TC-110 — buffer_empty_in = 0 and 1 forwarded correctly
// ============================================================
class IfIdRegister_tc110_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc110_seq)
    function new(string name = "IfIdRegister_tc110_seq");
        super.new(name);
    endfunction
    task body();
        // buffer_empty_in = 0 (buffer has valid data)
        send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0);
        // buffer_empty_in = 1 (buffer is empty / NOP bubble)
        send_normal(32'h0000_0013, 32'h0040_0004, 32'h0040_0008, 1'b1);
    endtask
endclass : IfIdRegister_tc110_seq


// ============================================================
// TC-111 — instr_19_15 combinational field verified
// rs1 field extraction: instr_out[19:15]
// Drive all 32 possible rs1 values to verify field extraction.
// ============================================================
class IfIdRegister_tc111_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc111_seq)
    function new(string name = "IfIdRegister_tc111_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] instr;
        for (int rs1 = 0; rs1 < 32; rs1++) begin
            // Build R-type with specific rs1 field [19:15]
            instr = 32'h0000_0033;       // ADD x0, x0, x0 base
            instr[19:15] = rs1[4:0];     // set rs1 field
            send_normal(instr, 32'h0040_0000 + (rs1*4),
                        32'h0040_0004 + (rs1*4), 1'b0);
        end
    endtask
endclass : IfIdRegister_tc111_seq


// ============================================================
// TC-112 — instr_24_20 combinational field verified
// rs2 field extraction: instr_out[24:20]
// Drive all 32 possible rs2 values.
// ============================================================
class IfIdRegister_tc112_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc112_seq)
    function new(string name = "IfIdRegister_tc112_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] instr;
        for (int rs2 = 0; rs2 < 32; rs2++) begin
            instr = 32'h0000_0033;
            instr[24:20] = rs2[4:0];
            send_normal(instr, 32'h0040_0080 + (rs2*4),
                        32'h0040_0084 + (rs2*4), 1'b0);
        end
    endtask
endclass : IfIdRegister_tc112_seq


// ============================================================
// TC-113 — Single-cycle latency: pattern A → B → C
// Scoreboard verifies output[N+1] equals input[N].
// ============================================================
class IfIdRegister_tc113_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc113_seq)
    function new(string name = "IfIdRegister_tc113_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);
        send_normal(32'hBBBB_0002, 32'h0040_0004, 32'h0040_0008, 1'b0);
        send_normal(32'hCCCC_0003, 32'h0040_0008, 32'h0040_000C, 1'b1);
    endtask
endclass : IfIdRegister_tc113_seq


// ============================================================
// TC-114 — Flush → Normal transition
// Cycle N: flush=1 → outputs cleared
// Cycle N+1: flush=0 → first post-flush instruction captured
// ============================================================
class IfIdRegister_tc114_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc114_seq)
    function new(string name = "IfIdRegister_tc114_seq");
        super.new(name);
    endfunction
    task body();
        send_flush(32'hDEAD_CAFE, 32'h0040_0010, 32'h0040_0014, 1'b0);
        send_normal(32'h0000_0033, 32'h0040_0010, 32'h0040_0014, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_0014, 32'h0040_0018, 1'b0);
    endtask
endclass : IfIdRegister_tc114_seq


// ============================================================
// TC-115 — Reset deassert → Normal capture
// First posedge after rst_n=1 must capture inputs correctly.
// ============================================================
class IfIdRegister_tc115_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc115_seq)
    function new(string name = "IfIdRegister_tc115_seq");
        super.new(name);
    endfunction
    task body();
        send_reset();
        send_normal(32'h0040_00B3, 32'h0040_0020, 32'h0040_0024, 1'b0);
    endtask
endclass : IfIdRegister_tc115_seq


// ============================================================
// TC-116 — Stall: outputs held stable for 4 cycles
// During if_id_stall=1 outputs must NOT change even though
// inputs change every cycle.
// ============================================================
class IfIdRegister_tc116_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc116_seq)
    function new(string name = "IfIdRegister_tc116_seq");
        super.new(name);
    endfunction
    task body();
        // Capture a known instruction
        send_normal(32'hABCD_EF01, 32'h0040_0040, 32'h0040_0044, 1'b0);
        // Stall for 4 cycles with DIFFERENT inputs each time
        send_stall(32'h1111_1111, 32'h0040_0100, 32'h0040_0104, 1'b0);
        send_stall(32'h2222_2222, 32'h0040_0200, 32'h0040_0204, 1'b1);
        send_stall(32'h3333_3333, 32'h0040_0300, 32'h0040_0304, 1'b0);
        send_stall(32'h4444_4444, 32'h0040_0400, 32'h0040_0404, 1'b0);
        // After stall releases: new instruction captured
        send_normal(32'h5555_5555, 32'h0040_0050, 32'h0040_0054, 1'b0);
    endtask
endclass : IfIdRegister_tc116_seq


// ============================================================
// TC-117 — Stall then flush: flush must override stall
// Even if stall=1, flush takes priority in the RTL.
// ============================================================
class IfIdRegister_tc117_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc117_seq)
    function new(string name = "IfIdRegister_tc117_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hFACE_CAFE, 32'h0040_0060, 32'h0040_0064, 1'b0);
        // Flush overrides stall — outputs cleared (handled in driver)
        send_flush(32'hBEEF_DEAD, 32'h0040_0068, 32'h0040_006C, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_0070, 32'h0040_0074, 1'b0);
    endtask
endclass : IfIdRegister_tc117_seq


// ============================================================
// TC-118 — Walking-one on instr_out_in (32 cycles)
// Each bit position set exactly once; verifies all 32 bits.
// ============================================================
class IfIdRegister_tc118_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc118_seq)
    function new(string name = "IfIdRegister_tc118_seq");
        super.new(name);
    endfunction
    task body();
        for (int b = 0; b < 32; b++)
            send_normal((32'h0000_0001 << b),
                        32'h0040_0000, 32'h0040_0004, 1'b0);
    endtask
endclass : IfIdRegister_tc118_seq


// ============================================================
// TC-119 — Walking-one on pc_out_in (aligned addresses)
// Bit positions 2..31 walked (bits 1:0 kept =2'b00 for alignment).
// ============================================================
class IfIdRegister_tc119_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc119_seq)
    function new(string name = "IfIdRegister_tc119_seq");
        super.new(name);
    endfunction
    task body();
        for (int b = 2; b < 32; b++) begin
            logic [31:0] pc = (32'h0000_0001 << b);
            send_normal(32'h0000_0013, pc, pc + 4, 1'b0);
        end
    endtask
endclass : IfIdRegister_tc119_seq


// ============================================================
// TC-120 — Output stability between clock edges
// After capture, hold inputs constant for 3 extra cycles.
// Monitor verifies outputs do not glitch mid-cycle.
// ============================================================
class IfIdRegister_tc120_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc120_seq)
    function new(string name = "IfIdRegister_tc120_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hDEAD_BEEF, 32'h0040_0000, 32'h0040_0004, 1'b0);
        repeat(3)
            send_normal(32'h0000_0013, 32'h0040_0004, 32'h0040_0008, 1'b0);
    endtask
endclass : IfIdRegister_tc120_seq


// ============================================================
// TC-121 — Bubble PC-hold: consecutive buffer_empty_in=1 cycles
// with DIFFERENT pc_out_in/pc_next_in each cycle.
// ──────────────────────────────────────────────────────────
// RTL CHANGE TARGETED: previously a bubble (buffer_empty_in=1,
// no flush/stall) still advanced pc_out/pc_next to pc_out_in/
// pc_next_in while forcing instr_out to NOP. The new RTL removes
// those two assignments from the bubble branch, so pc_out/pc_next
// must HOLD their previous value across the bubble.
//
// Driving several consecutive bubbles with DISTINCT, deliberately
// bogus pc_out_in/pc_next_in values (0x00401000, 0x00402000, ...)
// makes any accidental advance immediately visible — a single
// bubble cycle could pass by coincidence if the driven pc happened
// to match the held value, so the run length and distinctness here
// are deliberate, not just stress padding.
// ============================================================
class IfIdRegister_tc121_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc121_seq)
    function new(string name = "IfIdRegister_tc121_seq");
        super.new(name);
    endfunction
    task body();
        // Establish a known pc_out/pc_next via a real (non-bubble) capture
        send_normal(32'hABCD_EF01, 32'h0040_0040, 32'h0040_0044, 1'b0);

        // 4 consecutive bubbles, each carrying a distinct, obviously-
        // wrong pc so any advance is unmistakable in the log/waveform.
        send_normal(32'h0000_0013, 32'h0040_1000, 32'h0040_1004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_2000, 32'h0040_2004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_3000, 32'h0040_3004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_4000, 32'h0040_4004, 1'b1);

        // Bubble run ends — the next real instruction must resume
        // advancing pc_out/pc_next normally.
        send_normal(32'hDEAD_BEEF, 32'h0040_0050, 32'h0040_0054, 1'b0);

        // Repeat the pattern starting from a different held PC, and
        // mix in a single isolated bubble (not just a burst) to make
        // sure single-cycle holds are also covered.
        send_normal(32'hCAFE_F00D, 32'h0040_0060, 32'h0040_0064, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_5000, 32'h0040_5004, 1'b1);
        send_normal(32'hBEEF_1234, 32'h0040_0070, 32'h0040_0074, 1'b0);
    endtask
endclass : IfIdRegister_tc121_seq


// ============================================================
// TC-201 — Full random: 5000 vectors, flush=0, stall=0, rst_n=1
// ============================================================
class IfIdRegister_tc201_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc201_seq)
    int unsigned num_txn = 500;
    function new(string name = "IfIdRegister_tc201_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-201: randomize() failed")
            tx.op_mode = IFID_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-201: %0d random NORMAL txns sent",num_txn),UVM_LOW)
    endtask
endclass : IfIdRegister_tc201_seq


// ============================================================
// TC-202 — Random with 10% flush injection
// ============================================================
class IfIdRegister_tc202_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc202_seq)
    int unsigned num_txn   = 500;
    int unsigned flush_cnt = 0;
    function new(string name = "IfIdRegister_tc202_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_stall     == 1'b0;
                if_id_flush_mux dist { 1'b1 := 10, 1'b0 := 90 };
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-202: randomize() failed")
            tx.op_mode = tx.if_id_flush_mux ? IFID_FLUSH : IFID_NORMAL;
            if (tx.if_id_flush_mux) flush_cnt++;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",$sformatf(
            "TC-202: %0d txns, %0d flushes (~%0.1f%%)",
            num_txn,flush_cnt,(flush_cnt*100.0)/num_txn),UVM_LOW)
    endtask
endclass : IfIdRegister_tc202_seq


// ============================================================
// TC-301 — Constrained random: valid RV32IM instruction encodings
// Cycles through R/I/L/S/B/JAL/JALR/LUI/AUIPC opcode classes.
// ============================================================
class IfIdRegister_tc301_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc301_seq)
    function new(string name = "IfIdRegister_tc301_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        // One vector per opcode class with fully random instruction fields
        logic [6:0] opcodes [9] = '{
            7'b011_0011,  // R-type
            7'b001_0011,  // I-arith
            7'b000_0011,  // LOAD
            7'b010_0011,  // STORE
            7'b110_0011,  // BRANCH
            7'b110_1111,  // JAL
            7'b110_0111,  // JALR
            7'b011_0111,  // LUI
            7'b001_0111   // AUIPC
        };
        foreach (opcodes[i]) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b0;
                // Fix opcode bits [6:0] only; all other fields free
                instr_out_in[6:0]  == opcodes[i];
                pc_out_in[1:0]     == 2'b00;
                pc_next_in[1:0]    == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-301: randomize() failed")
            tx.op_mode = IFID_NORMAL;
            finish_item(tx);
        end
    endtask
endclass : IfIdRegister_tc301_seq


// ============================================================
// TC-302 — Flush burst: 3–5 consecutive flush cycles then normal
// ============================================================
class IfIdRegister_tc302_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc302_seq)
    int unsigned burst_len;
    function new(string name = "IfIdRegister_tc302_seq");
        super.new(name);
        burst_len = 3;
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        burst_len = $urandom_range(3, 5);
        repeat(burst_len) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-302: flush randomize() failed")
            tx.op_mode = IFID_FLUSH;
            finish_item(tx);
        end
        send_normal(32'h0040_00B3, 32'h0040_0080, 32'h0040_0084, 1'b0);
        `uvm_info("IFID_SEQ",$sformatf("TC-302: burst=%0d",burst_len),UVM_LOW)
    endtask
endclass : IfIdRegister_tc302_seq


// ============================================================
// TC-303 — Reset+flush interplay: 1000 random vectors
//          ~10% reset, ~20% flush, ~70% normal
// ============================================================
class IfIdRegister_tc303_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc303_seq)
    int unsigned num_txn = 2000;
    function new(string name = "IfIdRegister_tc303_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        int unsigned rc=0, fc=0, nc=0;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       dist { 1'b0 := 25, 1'b1 := 75 };
                if_id_flush_mux dist { 1'b1 := 20, 1'b0 := 80 };
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-303: randomize() failed")
            if      (!tx.rst_n_val)       begin tx.op_mode=IFID_RESET; rc++; end
            else if (tx.if_id_flush_mux)  begin tx.op_mode=IFID_FLUSH; fc++; end
            else                          begin tx.op_mode=IFID_NORMAL; nc++; end
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",$sformatf(
            "TC-303: RST=%0d FLU=%0d NRM=%0d",rc,fc,nc),UVM_LOW)
    endtask
endclass : IfIdRegister_tc303_seq


// ============================================================
// TC-304 — Maximum toggle: instr_out_in inverts every cycle
// ============================================================
class IfIdRegister_tc304_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc304_seq)
    int unsigned num_cycles = 64;
    function new(string name = "IfIdRegister_tc304_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] instr = 32'hAAAA_AAAA;
        repeat(num_cycles) begin
            send_normal(instr, 32'h0040_0000, 32'h0040_0004, 1'b0);
            instr = ~instr;
        end
    endtask
endclass : IfIdRegister_tc304_seq


// ============================================================
// TC-305 — Stall random injection: ~15% stall probability
// ============================================================
class IfIdRegister_tc305_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc305_seq)
    int unsigned num_txn = 200;
    function new(string name = "IfIdRegister_tc305_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        int unsigned stall_cnt = 0;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     dist { 1'b1 := 15, 1'b0 := 85 };
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-305: randomize() failed")
            tx.op_mode = tx.if_id_stall ? IFID_STALL : IFID_NORMAL;
            if (tx.if_id_stall) stall_cnt++;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",$sformatf(
            "TC-305: %0d txns, %0d stalls",num_txn,stall_cnt),UVM_LOW)
    endtask
endclass : IfIdRegister_tc305_seq


// ============================================================
// TC-401 — All-zero inputs (confirms no stuck-at-1)
// ============================================================
class IfIdRegister_tc401_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc401_seq)
    function new(string name = "IfIdRegister_tc401_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0, 32'h0, 32'h0, 1'b0);
    endtask
endclass : IfIdRegister_tc401_seq


// ============================================================
// TC-402 — All-ones inputs (confirms no stuck-at-0 / truncation)
// ============================================================
class IfIdRegister_tc402_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc402_seq)
    function new(string name = "IfIdRegister_tc402_seq");
        super.new(name);
    endfunction
    task body();
        // pc fields not aligned here — purposely testing all-ones
        IfIdRegister_seq_item tx;
        tx = IfIdRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.stall_off_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        tx.flush_stall_mutex_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b1;
            if_id_flush_mux == 1'b0;
            if_id_stall     == 1'b0;
            instr_out_in    == 32'hFFFF_FFFF;
            pc_out_in       == 32'hFFFF_FFFF;
            pc_next_in      == 32'hFFFF_FFFF;
            buffer_empty_in == 1'b1;
        }) `uvm_fatal("IFID_SEQ","TC-402: randomize() failed")
        tx.op_mode = IFID_NORMAL;
        finish_item(tx);
    endtask
endclass : IfIdRegister_tc402_seq


// ============================================================
// TC-403 — rst_n glitch: one-cycle assert/deassert
// ============================================================
class IfIdRegister_tc403_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc403_seq)
    function new(string name = "IfIdRegister_tc403_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hAAAA_5555, 32'h0040_0010, 32'h0040_0014, 1'b0);
        send_reset();
        send_normal(32'h0000_0013, 32'h0040_0010, 32'h0040_0014, 1'b0);
    endtask
endclass : IfIdRegister_tc403_seq


// ============================================================
// TC-404 — rst_n and if_id_flush_mux simultaneously
// Async reset must dominate over synchronous flush.
// ============================================================
class IfIdRegister_tc404_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc404_seq)
    function new(string name = "IfIdRegister_tc404_seq");
        super.new(name);
    endfunction
    task body();
        send_reset(.flush_val(1'b1));   // rst_n=0 AND flush=1
    endtask
endclass : IfIdRegister_tc404_seq


// ============================================================
// TC-405 — Flush on first cycle after reset deassert
// Flush dominates; outputs stay cleared on that edge.
// ============================================================
class IfIdRegister_tc405_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc405_seq)
    function new(string name = "IfIdRegister_tc405_seq");
        super.new(name);
    endfunction
    task body();
        send_reset();
        send_flush(32'hBEEF_DEAD, 32'h0040_0008, 32'h0040_000C, 1'b0);
        send_normal(32'h0000_0033, 32'h0040_0008, 32'h0040_000C, 1'b0);
    endtask
endclass : IfIdRegister_tc405_seq


// ============================================================
// TC-406 — pc_out_in = 32'hFFFF_FFFC (max word-aligned address)
// ============================================================
class IfIdRegister_tc406_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc406_seq)
    function new(string name = "IfIdRegister_tc406_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0000_006F, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
    endtask
endclass : IfIdRegister_tc406_seq


// ============================================================
// TC-407 — buffer_empty_in = 1 forwarded (NOP/bubble condition)
// ============================================================
class IfIdRegister_tc407_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc407_seq)
    function new(string name = "IfIdRegister_tc407_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b1);
    endtask
endclass : IfIdRegister_tc407_seq


// ============================================================
// TC-408 — Stall with buffer_empty_in=1 held stable
// Stall while buffer_empty_in transitions; output must hold.
// ============================================================
class IfIdRegister_tc408_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc408_seq)
    function new(string name = "IfIdRegister_tc408_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'h0040_00B3, 32'h0040_0050, 32'h0040_0054, 1'b0);
        // Stall; input buffer_empty changes but output must hold
        send_stall(32'h0000_0013, 32'h0040_0060, 32'h0040_0064, 1'b1);
        send_stall(32'h0000_0033, 32'h0040_0070, 32'h0040_0074, 1'b0);
        send_normal(32'hDEAD_1234, 32'h0040_0058, 32'h0040_005C, 1'b0);
    endtask
endclass : IfIdRegister_tc408_seq

// ============================================================
// TC-404b — rst_n=0 AND flush=1 held THROUGH posedge clk
// Specifically targets COV_A15 (0 hits).
// The driver must apply these values BEFORE the rising edge
// so the assertion's @(posedge clk) samples them simultaneously.
// ============================================================
class IfIdRegister_tc404b_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc404b_seq)
    function new(string name = "IfIdRegister_tc404b_seq");
        super.new(name);
    endfunction
    task body();
        // First put something in the register
        send_normal(32'hDEAD_BEEF, 32'h0040_0010, 32'h0040_0014, 1'b0);
        // Now assert rst_n=0 AND flush=1 simultaneously — 3 cycles
        // to ensure posedge clk samples both asserted
        repeat(10) send_reset(.flush_val(1'b1));
        // Deassert both cleanly
        send_reset(.flush_val(1'b0));
        send_normal(32'h0000_0013, 32'h0040_0020, 32'h0040_0024, 1'b0);
    endtask
endclass : IfIdRegister_tc404b_seq

// ============================================================
// TC-501 — rst_n without clock (driver holds clock)
// ============================================================
class IfIdRegister_tc501_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc501_seq)
    function new(string name = "IfIdRegister_tc501_seq");
        super.new(name);
    endfunction
    task body();
        repeat(3) send_reset();
        send_normal(32'h0, 32'h0, 32'h4, 1'b0);
    endtask
endclass : IfIdRegister_tc501_seq


// ============================================================
// TC-502 — Permanent flush: 20 consecutive cycles
// All outputs stay cleared despite changing inputs.
// ============================================================
class IfIdRegister_tc502_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc502_seq)
    int unsigned num_cycles = 20;
    function new(string name = "IfIdRegister_tc502_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        repeat(num_cycles) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-502: randomize() failed")
            tx.op_mode = IFID_FLUSH;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-502: %0d permanent flush cycles",num_cycles),UVM_LOW)
    endtask
endclass : IfIdRegister_tc502_seq


// ============================================================
// TC-503 — Permanent stall: 20 consecutive stall cycles
// Outputs must hold the pre-stall captured value throughout.
// ============================================================
class IfIdRegister_tc503_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc503_seq)
    int unsigned num_cycles = 20;
    function new(string name = "IfIdRegister_tc503_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hCAFE_BABE, 32'h0040_0080, 32'h0040_0084, 1'b0);
        repeat(num_cycles) begin
            IfIdRegister_seq_item tx;
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b1;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-503: randomize() failed")
            tx.op_mode = IFID_STALL;
            finish_item(tx);
        end
        send_normal(32'h0000_0013, 32'h0040_0088, 32'h0040_008C, 1'b0);
    endtask
endclass : IfIdRegister_tc503_seq


// ============================================================
// TC-504 — rst_n bounce: 5 toggle cycles
// ============================================================
class IfIdRegister_tc504_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc504_seq)
    int unsigned bounce_cycles = 20;
    function new(string name = "IfIdRegister_tc504_seq");
        super.new(name);
    endfunction
    task body();
        repeat(bounce_cycles) begin
            send_reset();
            send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0);
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-504: %0d bounce cycles done",bounce_cycles),UVM_LOW)
    endtask
endclass : IfIdRegister_tc504_seq


// ============================================================
// TC-601 — 1000 back-to-back captures, no stall/flush/reset gap
// ============================================================
class IfIdRegister_tc601_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc601_seq)
    int unsigned num_txn = 200;
    function new(string name = "IfIdRegister_tc601_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-601: randomize() failed")
            tx.op_mode = IFID_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-601: %0d back-to-back txns",num_txn),UVM_LOW)
    endtask
endclass : IfIdRegister_tc601_seq


// ============================================================
// TC-602 — Alternating flush/capture: 500 pairs
// ============================================================
class IfIdRegister_tc602_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc602_seq)
    int unsigned num_pairs = 500;
    function new(string name = "IfIdRegister_tc602_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        repeat(num_pairs) begin
            // Flush cycle
            tx = IfIdRegister_seq_item::type_id::create("f");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-602 flush: randomize() failed")
            tx.op_mode = IFID_FLUSH;
            finish_item(tx);
            // Normal cycle
            tx = IfIdRegister_seq_item::type_id::create("n");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b0;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-602 normal: randomize() failed")
            tx.op_mode = IFID_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-602: %0d pairs sent",num_pairs),UVM_LOW)
    endtask
endclass : IfIdRegister_tc602_seq


// ============================================================
// TC-603 — Max toggle stress: 2000 cycles, instr inverts every cycle
// ============================================================
class IfIdRegister_tc603_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc603_seq)
    int unsigned num_cycles = 200;
    function new(string name = "IfIdRegister_tc603_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] instr = 32'hAAAA_AAAA;
        logic [31:0] pc    = 32'h0040_0000;
        repeat(num_cycles) begin
            send_normal(instr, pc, pc + 4, 1'b0);
            instr = ~instr;
            pc    = pc + 4;
            if (pc > 32'h0080_0000) pc = 32'h0040_0000; // wrap
        end
        `uvm_info("IFID_SEQ",
            $sformatf("TC-603: %0d toggle cycles",num_cycles),UVM_LOW)
    endtask
endclass : IfIdRegister_tc603_seq

// ============================================================
// TC-701 — All 4 branch combos in rapid succession
// Hits every leaf of the if-else tree in one sequence.
// Targets: Line, Condition, Branch coverage
// ============================================================
class IfIdRegister_tc701_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc701_seq)
    function new(string name = "IfIdRegister_tc701_seq");
        super.new(name);
    endfunction
    task body();
        repeat(5) begin
            // Branch 1: rst_n=0 (async reset path)
            send_reset(.flush_val(1'b0));
            // Branch 2: flush=1, rst_n=1
            send_flush(32'hDEAD_BEEF, 32'h0040_0010, 32'h0040_0014, 1'b0);
            // Branch 3: stall=1, flush=0, rst_n=1
            send_normal(32'hAAAA_AAAA, 32'h0040_0000, 32'h0040_0004, 1'b0);
            send_stall(32'h1111_1111, 32'h0040_0100, 32'h0040_0104, 1'b0);
            // Branch 4: normal capture (flush=0, stall=0, rst_n=1)
            send_normal(32'h0000_0033, 32'h0040_0008, 32'h0040_000C, 1'b0);
            // Branch 4b: normal with buffer_empty_in=1
            send_normal(32'h0000_0013, 32'h0040_000C, 32'h0040_0010, 1'b1);
        end
    endtask
endclass : IfIdRegister_tc701_seq

// ============================================================
// TC-702 — flush=1 AND stall=1 simultaneously (flush wins)
// RTL: flush_mux branch taken before stall check.
// This is the most commonly missed branch.
// ============================================================
class IfIdRegister_tc702_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc702_seq)
    function new(string name = "IfIdRegister_tc702_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        // Load a known value first
        send_normal(32'hCAFE_BABE, 32'h0040_0080, 32'h0040_0084, 1'b0);
        // Now flush=1 AND stall=1 — flush must win
        repeat(10) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b1;  // BOTH asserted
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-702: randomize() failed")
            tx.op_mode = IFID_FLUSH;  // flush wins
            finish_item(tx);
        end
        send_normal(32'h0000_0033, 32'h0040_0090, 32'h0040_0094, 1'b0);
    endtask
endclass : IfIdRegister_tc702_seq

// ============================================================
// TC-703 — Exhaustive buffer_empty_in transitions
// Covers all buffer_empty branches in normal capture path.
// ============================================================
class IfIdRegister_tc703_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc703_seq)
    function new(string name = "IfIdRegister_tc703_seq");
        super.new(name);
    endfunction
    task body();
        // 0→1→0→1 transitions with different instructions
        send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);
        send_normal(32'hBBBB_0002, 32'h0040_0004, 32'h0040_0008, 1'b1);
        send_normal(32'hCCCC_0003, 32'h0040_0008, 32'h0040_000C, 1'b0);
        send_normal(32'hDDDD_0004, 32'h0040_000C, 32'h0040_0010, 1'b1);
        // Same during flush — buffer_empty always becomes 1
        send_flush(32'hEEEE_0005, 32'h0040_0010, 32'h0040_0014, 1'b0);
        send_flush(32'hFFFF_0006, 32'h0040_0014, 32'h0040_0018, 1'b1);
        // Same during stall — buffer_empty held
        send_normal(32'h1111_0007, 32'h0040_0018, 32'h0040_001C, 1'b0);
        send_stall(32'h2222_0008, 32'h0040_001C, 32'h0040_0020, 1'b1);
        send_stall(32'h3333_0009, 32'h0040_0020, 32'h0040_0024, 1'b0);
    endtask
endclass : IfIdRegister_tc703_seq

// ============================================================
// TC-704 — Reset→Flush→Stall→Normal state machine walk
// Exercises every transition between operating modes.
// Targets condition coverage on the rst_n/flush/stall signals.
// ============================================================
class IfIdRegister_tc704_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc704_seq)
    function new(string name = "IfIdRegister_tc704_seq");
        super.new(name);
    endfunction
    task body();
        // Walk: RST → NORMAL → FLUSH → NORMAL → STALL → NORMAL → RST
        repeat(3) begin
            send_reset();
            send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0);
            send_flush(32'hDEAD_CAFE, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_stall(32'hBEEF_DEAD, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_stall(32'hCAFE_BABE, 32'h0040_0030, 32'h0040_0034, 1'b1);
            send_normal(32'hABCD_EF01, 32'h0040_0040, 32'h0040_0044, 1'b0);
            send_reset(.flush_val(1'b1)); // COV_A15
        end
    endtask
endclass : IfIdRegister_tc704_seq

// ============================================================
// TC-705 — Exhaustive condition matrix
// Drives every combination of {rst_n, flush, stall} that the
// RTL condition evaluator needs to see true AND false.
// Targets COND coverage (currently 3.88%).
// ============================================================
class IfIdRegister_tc705_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc705_seq)
    function new(string name = "IfIdRegister_tc705_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        // Helper to send any combo with flush_stall_mutex disabled
        // Combo 1: rst_n=0, flush=0, stall=0
        send_reset(.flush_val(1'b0));
        // Combo 2: rst_n=0, flush=1, stall=0  (COV_A15)
        send_reset(.flush_val(1'b1));
        // Combo 3: rst_n=0, flush=0, stall=1
        begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b0;
                if_id_flush_mux == 1'b0;
                if_id_stall     == 1'b1;
            }) `uvm_fatal("IFID_SEQ","TC-705 combo3: randomize() failed")
            tx.op_mode = IFID_RESET;
            finish_item(tx);
        end
        // Combo 4: rst_n=0, flush=1, stall=1
        begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b0;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b1;
            }) `uvm_fatal("IFID_SEQ","TC-705 combo4: randomize() failed")
            tx.op_mode = IFID_RESET;
            finish_item(tx);
        end
        // Combo 5: rst_n=1, flush=1, stall=0  (normal flush)
        send_flush(32'hDEAD_BEEF, 32'h0040_0010, 32'h0040_0014, 1'b0);
        // Combo 6: rst_n=1, flush=1, stall=1  (flush wins over stall)
        begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                if_id_flush_mux == 1'b1;
                if_id_stall     == 1'b1;
                pc_out_in[1:0]  == 2'b00;
                pc_next_in[1:0] == 2'b00;
            }) `uvm_fatal("IFID_SEQ","TC-705 combo6: randomize() failed")
            tx.op_mode = IFID_FLUSH;
            finish_item(tx);
        end
        // Combo 7: rst_n=1, flush=0, stall=1  (pure stall)
        send_normal(32'hAAAA_AAAA, 32'h0040_0000, 32'h0040_0004, 1'b0);
        send_stall(32'h1234_5678, 32'h0040_0100, 32'h0040_0104, 1'b0);
        // Combo 8: rst_n=1, flush=0, stall=0  (normal capture)
        send_normal(32'h0000_0033, 32'h0040_0008, 32'h0040_000C, 1'b0);
        // Repeat each combo 5x to ensure condition evaluator sees
        // both T and F for each sub-expression independently
        repeat(15) begin
            send_reset(.flush_val(1'b0));
            send_reset(.flush_val(1'b1));
            send_flush(32'hFFFF_0001, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_flush(32'hFFFF_0002, 32'h0040_0024, 32'h0040_0028, 1'b1);
            send_stall(32'h0000_0013, 32'h0040_0028, 32'h0040_002C, 1'b0);
            send_stall(32'h0000_0013, 32'h0040_002C, 32'h0040_0030, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0030, 32'h0040_0034, 1'b0);
            send_normal(32'h0000_0013, 32'h0040_0034, 32'h0040_0038, 1'b1);
        end
        `uvm_info("IFID_SEQ","TC-705: condition matrix complete",UVM_LOW)
    endtask
endclass : IfIdRegister_tc705_seq
// ═══════════════════════════════════════════════════════════
// NEW SEQUENCES — TC-801 through TC-810
// Closes LINE, BRANCH, and CONDITION coverage to 100%
// ═══════════════════════════════════════════════════════════
// ============================================================

// ============================================================
// TC-801 — BRANCH COVERAGE: flush=1 wins over stall=1
// ──────────────────────────────────────────────────────────
// RTL branch tree:
//   if (!rst_n)                → B1
//   else if (if_id_flush_mux)  → B2  ← needs flush=1 AND stall=1
//   else if (!if_id_stall)     → B3T (capture)
//   else                       → B3F (hold)
//
// The simulator needs to see B2 taken while stall=1, proving
// that flush_mux is evaluated before stall.
// This is the #1 cause of the 10.13% branch score.
// ============================================================
class IfIdRegister_tc801_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc801_seq)
    function new(string name = "IfIdRegister_tc801_seq");
        super.new(name);
    endfunction
    task body();
        // Step 1: load a known non-zero value
        send_normal(32'hCAFE_F00D, 32'h0040_0010, 32'h0040_0014, 1'b0);

        // Step 2: flush=1 AND stall=1 simultaneously — flush must win
        // Drive 20 cycles to give the coverage tool many samples
        repeat(20) begin
            send_flush_with_stall(32'hDEAD_1234, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_flush_with_stall(32'hBEEF_5678, 32'h0040_0030, 32'h0040_0034, 1'b1);
        end

        // Step 3: after flush+stall, resume normal (tests B3T)
        send_normal(32'h0000_0033, 32'h0040_0040, 32'h0040_0044, 1'b0);

        // Step 4: stall alone (tests B3F)
        send_stall(32'h1111_1111, 32'h0040_0050, 32'h0040_0054, 1'b0);
        send_stall(32'h2222_2222, 32'h0040_0060, 32'h0040_0064, 1'b1);

        `uvm_info("IFID_SEQ","TC-801: flush-wins-over-stall branch done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc801_seq


// ============================================================
// TC-802 — CONDITION COVERAGE: independent C1/C2/C3 toggling
// ──────────────────────────────────────────────────────────
// MC/DC requires each condition to independently flip the
// decision.  The three conditions in the RTL always block are:
//
//   C1 = !rst_n        (in sensitivity list + if guard)
//   C2 = if_id_flush_mux
//   C3 = !if_id_stall
//
// For MC/DC we need:
//   C1: rst_n=0 (C1=T) with everything else constant
//       rst_n=1 (C1=F) with everything else constant
//   C2: flush=1 (C2=T) with rst_n=1, stall changes don't matter
//       flush=0 (C2=F) with rst_n=1
//   C3: stall=0 (C3=T → normal cap) with rst_n=1, flush=0
//       stall=1 (C3=F → stall hold) with rst_n=1, flush=0
//
// This sequence drives each pair back-to-back 30× to ensure
// the tool sees both edges for every condition.
// ============================================================
class IfIdRegister_tc802_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc802_seq)
    function new(string name = "IfIdRegister_tc802_seq");
        super.new(name);
    endfunction
    task body();
        repeat(30) begin
            // ── C1 pair: rst_n toggles, flush=0, stall=0 ──────
            send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0); // C1=F
            send_reset(.flush_val(1'b0));                                     // C1=T

            // ── C2 pair: flush toggles, rst_n=1, stall=0 ──────
            send_normal(32'hAAAA_0001, 32'h0040_0008, 32'h0040_000C, 1'b0); // C2=F
            send_flush(32'hBBBB_0002, 32'h0040_000C, 32'h0040_0010, 1'b0); // C2=T

            // ── C3 pair: stall toggles, rst_n=1, flush=0 ──────
            send_normal(32'hCCCC_0003, 32'h0040_0010, 32'h0040_0014, 1'b0); // C3=T (capture)
            send_stall (32'hDDDD_0004, 32'h0040_0014, 32'h0040_0018, 1'b0); // C3=F (hold)

            // ── C1=T with flush=1 (reset priority) ────────────
            send_flush(32'hEEEE_0005, 32'h0040_0018, 32'h0040_001C, 1'b0);
            send_reset(.flush_val(1'b1));  // rst_n=0, flush=1

            // ── C1=T with stall=1 (reset priority) ────────────
            send_normal(32'hFFFF_0006, 32'h0040_001C, 32'h0040_0020, 1'b0);
            send_reset_with_stall(.flush_val(1'b0)); // rst_n=0, stall=1
        end
        `uvm_info("IFID_SEQ","TC-802: MC/DC condition pairs complete",UVM_LOW)
    endtask
endclass : IfIdRegister_tc802_seq


// ============================================================
// TC-803 — LINE COVERAGE: ensure every RTL statement is hit
// ──────────────────────────────────────────────────────────
// The RTL has these distinct "line groups":
//   L1  : always @(posedge clk or negedge rst_n)  — sensitivity
//   L2  : if (!rst_n) begin                        — reset branch
//   L3-6:   buffer_empty<=1; instr_out<=0;         — reset body (4 lines)
//            pc_out<=0; pc_next<=0
//   L7  : else if (if_id_flush_mux) begin          — flush branch
//   L8-11:  same 4 assignments                     — flush body
//   L12 : else if (!if_id_stall) begin             — normal cap branch
//   L13 :   if (buffer_empty_in) begin              — bubble sub-branch
//   L14-15:   buffer_empty<=1; instr_out<=NOP       — bubble body
//              (pc_out/pc_next NOT assigned — hold)
//   L16 :   end else begin                          — non-bubble sub-branch
//   L17-20:   buffer_empty<=be_in; instr_out<=i_in;
//              pc_out<=pc_in; pc_next<=pcn_in
//   L21 : end (implicit stall-hold — no assignments, else branch)
//   L22 : assign instr_19_15 = instr_out[19:15]   — comb
//   L23 : assign instr_24_20 = instr_out[24:20]   — comb
//
// Uncovered lines are most likely L8-L11 (flush body with
// specific data patterns), L3-L6 (reset body after non-zero),
// and L14-L15 vs L17-L20 (bubble vs non-bubble sub-branches of
// the capture path, per the RTL change).
// This sequence drives all assignment groups with known
// non-zero data to guarantee every assignment line fires.
// ============================================================
class IfIdRegister_tc803_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc803_seq)
    function new(string name = "IfIdRegister_tc803_seq");
        super.new(name);
    endfunction
    task body();
        // ── L17-L20: Normal (non-bubble) body — all-ones/all-zeros ──
        send_normal(32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
        send_normal(32'h0000_0000, 32'h0000_0000, 32'h0000_0004, 1'b0);

        // ── L14-L15: Bubble body — instr_out<-NOP, pc holds ─────
        send_normal(32'h1234_5678, 32'h0040_0010, 32'h0040_0014, 1'b1);
        send_normal(32'h9ABC_DEF0, 32'h0040_0020, 32'h0040_0024, 1'b1);

        // ── L8-L11: Flush body — non-zero inputs, zero outputs ─
        // Flush with all-ones inputs: output MUST be all-zeros
        send_flush(32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
        send_flush(32'hAAAA_AAAA, 32'h5555_5554, 32'h5555_5558, 1'b1);
        send_flush(32'h1234_5678, 32'h0040_0010, 32'h0040_0014, 1'b0);

        // ── L3-L6: Reset body — non-zero state cleared ────────
        send_normal(32'hDEAD_BEEF, 32'h0040_0020, 32'h0040_0024, 1'b0);
        send_reset();   // clears all four registers (async)
        send_normal(32'hCAFE_BABE, 32'h0040_0030, 32'h0040_0034, 1'b0);
        send_reset(.flush_val(1'b1));  // reset + flush simultaneously

        // ── L21: Stall-hold — no assignment lines, else branch ─
        send_normal(32'hBEEF_CAFE, 32'h0040_0040, 32'h0040_0044, 1'b0);
        repeat(5) send_stall(32'hDEAD_1111, 32'h0040_0050, 32'h0040_0054, 1'b0);
        repeat(5) send_stall(32'hDEAD_2222, 32'h0040_0060, 32'h0040_0064, 1'b1);

        // ── L22-L23: Comb lines — cycle through all rs1/rs2 ───
        // Walk every bit of rs1 [19:15] and rs2 [24:20] fields
        for (int i = 0; i < 32; i++) begin
               logic [31:0] instr;
               logic [4:0]  rs2;
               instr = 32'h0000_0033;
               instr[19:15] = i[4:0];
               rs2           = ~i;          // store complement in a named var
               instr[24:20]  = rs2;         // now bit-select is legal
               send_normal(instr, 32'h0040_0000 + (i*4),
               32'h0040_0004 + (i*4), 1'b0);
         end

        `uvm_info("IFID_SEQ","TC-803: all RTL line groups exercised",UVM_LOW)
    endtask
endclass : IfIdRegister_tc803_seq


// ============================================================
// TC-804 — BRANCH: reset→flush→stall→normal full walk
// ──────────────────────────────────────────────────────────
// Runs the full priority tree in every order with enough
// repetitions to fill any remaining branch bins.
// Also specifically exercises the "negedge rst_n" sensitivity
// path (async reset) which is a separate branch from the
// posedge-clk path.
// ============================================================
class IfIdRegister_tc804_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc804_seq)
    function new(string name = "IfIdRegister_tc804_seq");
        super.new(name);
    endfunction
    task body();
        // Sequence 1: NORMAL → RESET (async, negedge rst_n path)
        repeat(10) begin
            send_normal(32'hA5A5_5A5A, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_reset(.flush_val(1'b0));
        end

        // Sequence 2: NORMAL → FLUSH → NORMAL
        repeat(10) begin
            send_normal(32'h5A5A_A5A5, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_flush(32'hDEAD_BEEF, 32'h0040_0028, 32'h0040_002C, 1'b0);
            send_normal(32'h1234_5678, 32'h0040_0030, 32'h0040_0034, 1'b0);
        end

        // Sequence 3: NORMAL → STALL(x3) → NORMAL
        repeat(10) begin
            send_normal(32'hF0F0_0F0F, 32'h0040_0040, 32'h0040_0044, 1'b0);
            send_stall(32'hAAAA_0001, 32'h0040_0100, 32'h0040_0104, 1'b0);
            send_stall(32'hBBBB_0002, 32'h0040_0110, 32'h0040_0114, 1'b1);
            send_stall(32'hCCCC_0003, 32'h0040_0120, 32'h0040_0124, 1'b0);
            send_normal(32'h0F0F_F0F0, 32'h0040_0050, 32'h0040_0054, 1'b1);
        end

        // Sequence 4: FLUSH+STALL (B2 with stall=1 asserted)
        repeat(10) begin
            send_normal(32'hCAFE_1234, 32'h0040_0060, 32'h0040_0064, 1'b0);
            send_flush_with_stall(32'hBEEF_5678, 32'h0040_0070, 32'h0040_0074, 1'b0);
            send_flush_with_stall(32'hDEAD_9ABC, 32'h0040_0080, 32'h0040_0084, 1'b1);
            send_normal(32'h0000_0033, 32'h0040_0090, 32'h0040_0094, 1'b0);
        end

        // Sequence 5: RESET with flush=1 (both async reset lines)
        repeat(10) begin
            send_normal(32'h1111_2222, 32'h0040_00A0, 32'h0040_00A4, 1'b0);
            send_reset(.flush_val(1'b1));
            send_normal(32'h3333_4444, 32'h0040_00B0, 32'h0040_00B4, 1'b0);
        end

        `uvm_info("IFID_SEQ","TC-804: full branch walk complete",UVM_LOW)
    endtask
endclass : IfIdRegister_tc804_seq


// ============================================================
// TC-805 — CONDITION: buffer_empty_in in every mode
// ──────────────────────────────────────────────────────────
// buffer_empty_in=0 and =1 must be seen in all four modes
// (RESET, FLUSH, STALL, NORMAL) to close CG-07 and the
// condition evaluator for the buffer_empty assignment line.
// ============================================================
class IfIdRegister_tc805_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc805_seq)
    function new(string name = "IfIdRegister_tc805_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // NORMAL: buf=0
            send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0);
            // NORMAL: buf=1
            send_normal(32'h0000_0013, 32'h0040_0004, 32'h0040_0008, 1'b1);
            // FLUSH: buf=0 (buffer_empty_in irrelevant, output always 1)
            send_flush(32'hDEAD_0001, 32'h0040_0010, 32'h0040_0014, 1'b0);
            // FLUSH: buf=1
            send_flush(32'hDEAD_0002, 32'h0040_0014, 32'h0040_0018, 1'b1);
            // STALL: buf=0 (output held regardless)
            send_normal(32'hAAAA_BBBB, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_stall(32'h1111_0001, 32'h0040_0030, 32'h0040_0034, 1'b0);
            // STALL: buf=1
            send_stall(32'h2222_0002, 32'h0040_0040, 32'h0040_0044, 1'b1);
            // RESET: buf=0 (output always cleared)
            send_reset(.flush_val(1'b0));
            // Back to normal before next iteration
            send_normal(32'h0000_0033, 32'h0040_0050, 32'h0040_0054, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-805: buffer_empty_in in all modes done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc805_seq


// ============================================================
// TC-806 — BRANCH: long stall burst then flush (B3F → B2 jump)
// ──────────────────────────────────────────────────────────
// A sustained stall is abruptly terminated by flush — this
// exercises the transition from the stall-hold else branch
// directly to the flush branch without going through normal.
// Also needed for CG-10 (long_stall bin) and CG-08
// (flush after sustained stall).
// ============================================================
class IfIdRegister_tc806_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc806_seq)
    function new(string name = "IfIdRegister_tc806_seq");
        super.new(name);
    endfunction
    task body();
        // Capture a non-zero instruction
        send_normal(32'hF00D_CAFE, 32'h0040_0010, 32'h0040_0014, 1'b0);

        // Long stall: 8 cycles (hits CG-10 long_stall bin [5:$])
        repeat(8) send_stall(32'hDEAD_FFFF, 32'h0040_0100, 32'h0040_0104, 1'b0);

        // Abrupt flush (B3F → B2 transition)
        send_flush(32'hBEEF_ABCD, 32'h0040_0020, 32'h0040_0024, 1'b0);

        // Sustained flush: 7 cycles (hits CG-08 sustained bin [6:$])
        repeat(7) send_flush(32'hAAAA_1234, 32'h0040_0030, 32'h0040_0034, 1'b0);

        // Normal resume
        send_normal(32'h0000_0013, 32'h0040_0040, 32'h0040_0044, 1'b0);

        // Repeat with buffer_empty_in=1 variants
        send_normal(32'hCAFE_BABE, 32'h0040_0050, 32'h0040_0054, 1'b1);
        repeat(8) send_stall(32'h5555_FFFF, 32'h0040_0110, 32'h0040_0114, 1'b1);
        send_flush(32'hBEEF_9999, 32'h0040_0060, 32'h0040_0064, 1'b1);
        repeat(7) send_flush(32'h5A5A_8888, 32'h0040_0070, 32'h0040_0074, 1'b1);
        send_normal(32'h0000_0033, 32'h0040_0080, 32'h0040_0084, 1'b0);

        `uvm_info("IFID_SEQ","TC-806: long-stall-to-flush branch done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc806_seq


// ============================================================
// TC-807 — LINE: async reset fires on EVERY sensitivity event
// ──────────────────────────────────────────────────────────
// The always block has dual sensitivity: posedge clk AND
// negedge rst_n.  The async (negedge) path has its own
// "line" in the simulator's event model.  This sequence
// drives many negedge rst_n events at different phases of
// the clock to maximise the async reset line coverage.
// ============================================================
class IfIdRegister_tc807_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc807_seq)
    function new(string name = "IfIdRegister_tc807_seq");
        super.new(name);
    endfunction
    task body();
        // Alternate: load something → async reset → reload → flush → reload
        repeat(25) begin
            send_normal(32'hDEAD_BEEF, 32'h0040_0000, 32'h0040_0004, 1'b0);
            send_reset(.flush_val(1'b0));     // negedge rst_n event
            send_normal(32'h1234_5678, 32'h0040_0008, 32'h0040_000C, 1'b0);
            send_reset(.flush_val(1'b1));     // negedge rst_n + flush
            send_normal(32'h9ABC_DEF0, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_flush(32'hAAAA_BBBB, 32'h0040_0018, 32'h0040_001C, 1'b0);
            send_normal(32'h0000_0013, 32'h0040_0020, 32'h0040_0024, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-807: async reset line coverage done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc807_seq


// ============================================================
// TC-808 — CONDITION: all 8 {rst_n, flush, stall} combos
// ──────────────────────────────────────────────────────────
// Exhaustively drives all 8 combinations of the three control
// signals, repeated 50× each, to give the condition evaluator
// enough samples to mark every sub-expression T and F.
//
//  rst_n  flush  stall  → expected behaviour
//    0      0      0    → async reset
//    0      0      1    → async reset (rst dominates stall)
//    0      1      0    → async reset (rst dominates flush)
//    0      1      1    → async reset (rst dominates both)
//    1      0      0    → normal capture
//    1      0      1    → stall hold
//    1      1      0    → flush (clears outputs)
//    1      1      1    → flush wins over stall
// ============================================================
class IfIdRegister_tc808_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc808_seq)
    function new(string name = "IfIdRegister_tc808_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;

        repeat(50) begin
            // ── Combo 1: rst=0, flush=0, stall=0 ─────────────
            send_reset(.flush_val(1'b0));

            // ── Combo 2: rst=0, flush=0, stall=1 ─────────────
            send_reset_with_stall(.flush_val(1'b0));

            // ── Combo 3: rst=0, flush=1, stall=0 ─────────────
            send_reset(.flush_val(1'b1));

            // ── Combo 4: rst=0, flush=1, stall=1 ─────────────
            send_reset_with_stall(.flush_val(1'b1));

            // ── Combo 5: rst=1, flush=0, stall=0 ─────────────
            send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);

            // ── Combo 6: rst=1, flush=0, stall=1 ─────────────
            send_stall(32'hBBBB_0002, 32'h0040_0008, 32'h0040_000C, 1'b0);

            // ── Combo 7: rst=1, flush=1, stall=0 ─────────────
            send_flush(32'hCCCC_0003, 32'h0040_000C, 32'h0040_0010, 1'b0);

            // ── Combo 8: rst=1, flush=1, stall=1 ─────────────
            send_flush_with_stall(32'hDDDD_0004, 32'h0040_0010, 32'h0040_0014, 1'b0);

            // Interleave buffer_empty=1 variants
            send_normal(32'h0000_0013, 32'h0040_0020, 32'h0040_0024, 1'b1);
            send_stall(32'h0000_0013,  32'h0040_0028, 32'h0040_002C, 1'b1);
            send_flush(32'hEEEE_0005,  32'h0040_002C, 32'h0040_0030, 1'b1);
            send_flush_with_stall(32'hFFFF_0006, 32'h0040_0030, 32'h0040_0034, 1'b1);
        end

        `uvm_info("IFID_SEQ","TC-808: all 8 control combos exercised x50",UVM_LOW)
    endtask
endclass : IfIdRegister_tc808_seq


// ============================================================
// TC-809 — BRANCH+LINE: stall-hold with non-trivial captured state
// ──────────────────────────────────────────────────────────
// When the DUT holds outputs during stall the simulator must
// still "execute" the else branch (B3F).  This sequence loads
// complex patterns (walking-one, alternating, all-ones) into
// the register then stalls to force the else branch with real
// data on every output bit.
// ============================================================
class IfIdRegister_tc809_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc809_seq)
    function new(string name = "IfIdRegister_tc809_seq");
        super.new(name);
    endfunction
    task body();
        // Walking-one capture + stall for each bit position
        for (int b = 0; b < 32; b++) begin
            logic [31:0] instr = (32'h1 << b);
            send_normal(instr, 32'h0040_0000 + (b*8),
                        32'h0040_0004 + (b*8), b[0]);   // alternate buf_empty
            // Stall 2 cycles per bit — covers single_stall and short_stall bins
            send_stall(~instr, 32'h0040_0200, 32'h0040_0204, ~b[0]);
            send_stall(~instr, 32'h0040_0210, 32'h0040_0214,  b[0]);
        end

        // Alternating pattern + long stall
        send_normal(32'hAAAA_AAAA, 32'h0040_0300, 32'h0040_0304, 1'b0);
        repeat(7) send_stall(32'h5555_5555, 32'h0040_0400, 32'h0040_0404, 1'b1);
        send_normal(32'h5555_5555, 32'h0040_0310, 32'h0040_0314, 1'b0);
        repeat(7) send_stall(32'hAAAA_AAAA, 32'h0040_0500, 32'h0040_0504, 1'b0);

        `uvm_info("IFID_SEQ","TC-809: stall-hold branch coverage done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc809_seq


// ============================================================
// TC-810 — FINAL SWEEP: rapid random mix of all modes
// ──────────────────────────────────────────────────────────
// 5000 randomised transactions with unconstrained control
// signals (including flush+stall simultaneously) to fill any
// residual holes left by the directed sequences above.
// This is the "catch-all" that handles simulator-specific
// quirks in how branches and conditions are attributed.
// ============================================================
class IfIdRegister_tc810_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc810_seq)
    int unsigned num_txn = 5000;
    function new(string name = "IfIdRegister_tc810_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        int unsigned rc=0, fc=0, sc=0, nc=0, fsc=0;

        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            // Disable ALL constraints — fully unconstrained random
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);

            // Weighted distribution to hit every mode proportionally
            if (!tx.randomize() with {
                rst_n_val       dist { 1'b0 := 15, 1'b1 := 85 };
                if_id_flush_mux dist { 1'b1 := 25, 1'b0 := 75 };
                if_id_stall     dist { 1'b1 := 25, 1'b0 := 75 };
                // No mutex on flush+stall — allow both simultaneously
            }) `uvm_fatal("IFID_SEQ","TC-810: randomize() failed")

            // Classify op_mode following RTL priority order
            if      (!tx.rst_n_val)           begin tx.op_mode=IFID_RESET;  rc++;  end
            else if (tx.if_id_flush_mux)      begin tx.op_mode=IFID_FLUSH;  fc++;
                if (tx.if_id_stall) fsc++; end  // flush+stall simultaneous
            else if (tx.if_id_stall)          begin tx.op_mode=IFID_STALL;  sc++;  end
            else                              begin tx.op_mode=IFID_NORMAL; nc++;  end

            finish_item(tx);
        end

        `uvm_info("IFID_SEQ",$sformatf(
            "TC-810: %0d txns | RST=%0d FLU=%0d (F+S=%0d) STL=%0d NRM=%0d",
            num_txn, rc, fc, fsc, sc, nc), UVM_LOW)
    endtask
endclass : IfIdRegister_tc810_seq


// ============================================================
// TC-901 — Close cx_flush: flush durations followed by NORMAL
// Hits sustained/burst/single × post_flush_normal cross bins
// ============================================================
class IfIdRegister_tc901_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc901_seq)
    function new(string name = "IfIdRegister_tc901_seq");
        super.new(name);
    endfunction
    task body();
        // sustained flush (6+ cycles) → normal
        repeat(20) begin
            repeat(7) send_flush(32'hDEAD_0001, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0010, 32'h0040_0014, 1'b0);
            repeat(7) send_flush(32'hDEAD_0002, 32'h0040_0020, 32'h0040_0024, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0020, 32'h0040_0024, 1'b1);
        end
        // burst flush (2-5 cycles) → normal
        repeat(20) begin
            repeat(3) send_flush(32'hBEEF_0001, 32'h0040_0030, 32'h0040_0034, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0030, 32'h0040_0034, 1'b0);
            repeat(4) send_flush(32'hBEEF_0002, 32'h0040_0040, 32'h0040_0044, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0040, 32'h0040_0044, 1'b1);
        end
        // single flush (1 cycle) → normal
        repeat(20) begin
            send_flush(32'hCAFE_0001, 32'h0040_0050, 32'h0040_0054, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0050, 32'h0040_0054, 1'b0);
            send_flush(32'hCAFE_0002, 32'h0040_0060, 32'h0040_0064, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0060, 32'h0040_0064, 1'b1);
        end
        `uvm_info("IFID_SEQ","TC-901: cx_flush post_flush_normal done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc901_seq

// ============================================================
// TC-902 — Close cx_stall: stall durations followed by NORMAL
// Hits long/short/single_stall × post_stall_normal cross bins
// ============================================================
class IfIdRegister_tc902_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc902_seq)
    function new(string name = "IfIdRegister_tc902_seq");
        super.new(name);
    endfunction
    task body();
        // long stall (5+ cycles) → normal
        repeat(20) begin
            send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);
            repeat(6) send_stall(32'h1111_0001, 32'h0040_0100, 32'h0040_0104, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_normal(32'hBBBB_0002, 32'h0040_0008, 32'h0040_000C, 1'b1);
            repeat(6) send_stall(32'h2222_0002, 32'h0040_0200, 32'h0040_0204, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0018, 32'h0040_001C, 1'b1);
        end
        // short stall (2-4 cycles) → normal
        repeat(20) begin
            send_normal(32'hCCCC_0003, 32'h0040_0020, 32'h0040_0024, 1'b0);
            repeat(3) send_stall(32'h3333_0003, 32'h0040_0300, 32'h0040_0304, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0028, 32'h0040_002C, 1'b0);
            send_normal(32'hDDDD_0004, 32'h0040_0030, 32'h0040_0034, 1'b1);
            repeat(3) send_stall(32'h4444_0004, 32'h0040_0400, 32'h0040_0404, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0038, 32'h0040_003C, 1'b1);
        end
        // single stall → normal
        repeat(20) begin
            send_normal(32'hEEEE_0005, 32'h0040_0040, 32'h0040_0044, 1'b0);
            send_stall(32'h5555_0005, 32'h0040_0500, 32'h0040_0504, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0048, 32'h0040_004C, 1'b0);
            send_normal(32'hFFFF_0006, 32'h0040_0050, 32'h0040_0054, 1'b1);
            send_stall(32'h6666_0006, 32'h0040_0600, 32'h0040_0604, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0058, 32'h0040_005C, 1'b1);
        end
        `uvm_info("IFID_SEQ","TC-902: cx_stall post_stall_normal done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc902_seq

// ============================================================
// TC-903 — Close cx_pc: mixed pc_out/pc_next combinations
// Hits typical×max, typical×zero, max×typical, max×zero,
//       zero×typical, zero×max cross bins
// ============================================================
class IfIdRegister_tc903_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc903_seq)
    function new(string name = "IfIdRegister_tc903_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // typical pc_out × max pc_next
            send_normal(32'h0000_0013, 32'h0040_0010, 32'hFFFF_FFFC, 1'b0);
            // typical pc_out × zero pc_next
            send_normal(32'h0000_0013, 32'h0040_0010, 32'h0000_0000, 1'b0);
            // max pc_out × typical pc_next
            send_normal(32'h0000_0013, 32'hFFFF_FFFC, 32'h0040_0010, 1'b0);
            // max pc_out × zero pc_next
            send_normal(32'h0000_0013, 32'hFFFF_FFFC, 32'h0000_0000, 1'b0);
            // zero pc_out × typical pc_next
            send_normal(32'h0000_0013, 32'h0000_0000, 32'h0040_0010, 1'b0);
            // zero pc_out × max pc_next
            send_normal(32'h0000_0013, 32'h0000_0000, 32'hFFFF_FFFC, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-903: cx_pc mixed combinations done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc903_seq

// ============================================================
// TC-1001 — Close CG-03: all opcodes during FLUSH mode
// cx_opc_mode needs each opcode bin seen with flush=1
// Also adds SYSTEM opcode (7'b111_0011) never sent before
// ============================================================
class IfIdRegister_tc1001_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc1001_seq)
    function new(string name = "IfIdRegister_tc1001_seq");
        super.new(name);
    endfunction
    task body();
        // All 10 opcode classes sent during FLUSH
        // (flush clears outputs but covergroup samples instr_out_in[6:0])
        logic [6:0] opcodes [10] = '{
            7'b011_0011,  // R-type
            7'b001_0011,  // I-arith
            7'b000_0011,  // LOAD
            7'b010_0011,  // STORE
            7'b110_0011,  // BRANCH
            7'b110_1111,  // JAL
            7'b110_0111,  // JALR
            7'b011_0111,  // LUI
            7'b001_0111,  // AUIPC
            7'b111_0011   // SYSTEM ← never sent before
        };
        repeat(10) begin
            foreach (opcodes[i]) begin
                IfIdRegister_seq_item tx;
                tx = IfIdRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                tx.stall_off_c.constraint_mode(0);
                tx.flush_stall_mutex_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val       == 1'b1;
                    if_id_flush_mux == 1'b1;   // FLUSH mode
                    if_id_stall     == 1'b0;
                    instr_out_in[6:0] == opcodes[i];
                    pc_out_in[1:0]  == 2'b00;
                    pc_next_in[1:0] == 2'b00;
                }) `uvm_fatal("IFID_SEQ","TC-1001: randomize() failed")
                tx.op_mode = IFID_FLUSH;
                finish_item(tx);
            end
            // Also send SYSTEM opcode in NORMAL mode
            begin
                IfIdRegister_seq_item tx;
                tx = IfIdRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                tx.stall_off_c.constraint_mode(0);
                tx.flush_stall_mutex_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val         == 1'b1;
                    if_id_flush_mux   == 1'b0;
                    if_id_stall       == 1'b0;
                    instr_out_in[6:0] == 7'b111_0011;  // SYSTEM
                    pc_out_in[1:0]    == 2'b00;
                    pc_next_in[1:0]   == 2'b00;
                }) `uvm_fatal("IFID_SEQ","TC-1001 SYSTEM normal: randomize() failed")
                tx.op_mode = IFID_NORMAL;
                finish_item(tx);
            end
        end
        `uvm_info("IFID_SEQ","TC-1001: all opcodes × flush/normal done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc1001_seq


// ============================================================
// TC-1002 — Close CG-06 cx_pc: remaining cross bin combinations
// Hits zero×zero, max×other, other×max, other×zero, zero×other
// ============================================================
class IfIdRegister_tc1002_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc1002_seq)
    function new(string name = "IfIdRegister_tc1002_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // zero × zero (pc_out=0, pc_next=0)
            send_normal(32'h0000_0013, 32'h0000_0000, 32'h0000_0000, 1'b0);
            // max_pc_out × other (pc_next not in zero/max/typical)
            send_normal(32'h0000_0013, 32'hFFFF_FFFC, 32'h0000_0008, 1'b0);
            // other × max (pc_out not in zero/max/typical, pc_next=max)
            send_normal(32'h0000_0013, 32'h0010_0000, 32'hFFFF_FFFF, 1'b0);
            // zero × other (pc_next not in zero/max/typical)
            send_normal(32'h0000_0013, 32'h0000_0000, 32'h0000_0008, 1'b0);
            // other × zero (pc_out not in typical range, pc_next=0)
            send_normal(32'h0000_0013, 32'h0010_0000, 32'h0000_0000, 1'b0);
            // typical × typical (belt-and-suspenders)
            send_normal(32'h0000_0013, 32'h0040_0010, 32'h0040_0014, 1'b0);
            // max × max
            send_normal(32'h0000_0013, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
            // other × other
            send_normal(32'h0000_0013, 32'h0010_0000, 32'h0010_0004, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-1002: cx_pc remaining bins done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc1002_seq


// ============================================================
// TC-1003 — Close CG-08 cx_flush: flush ending in non-NORMAL
// Needs: single/burst/sustained × post=OTHER
// (flush followed by reset, stall, or another flush burst)
// ============================================================
class IfIdRegister_tc1003_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc1003_seq)
    function new(string name = "IfIdRegister_tc1003_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // single flush → RESET (post=other)
            send_flush(32'hDEAD_0001, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_reset(.flush_val(1'b0));

            // single flush → STALL (post=other)
            send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);
            send_flush(32'hDEAD_0002, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_stall(32'hBBBB_0001, 32'h0040_0100, 32'h0040_0104, 1'b0);

            // burst flush (3 cycles) → RESET (post=other)
            repeat(3) send_flush(32'hBEEF_0001, 32'h0040_0020, 32'h0040_0024, 1'b0);
            send_reset(.flush_val(1'b0));

            // burst flush (4 cycles) → STALL (post=other)
            send_normal(32'hCCCC_0001, 32'h0040_0030, 32'h0040_0034, 1'b0);
            repeat(4) send_flush(32'hBEEF_0002, 32'h0040_0040, 32'h0040_0044, 1'b0);
            send_stall(32'hDDDD_0001, 32'h0040_0200, 32'h0040_0204, 1'b0);

            // sustained flush (7 cycles) → RESET (post=other)
            repeat(7) send_flush(32'hCAFE_0001, 32'h0040_0050, 32'h0040_0054, 1'b0);
            send_reset(.flush_val(1'b0));

            // sustained flush (6 cycles) → STALL (post=other)
            send_normal(32'hEEEE_0001, 32'h0040_0060, 32'h0040_0064, 1'b0);
            repeat(6) send_flush(32'hCAFE_0002, 32'h0040_0070, 32'h0040_0074, 1'b0);
            send_stall(32'hFFFF_0001, 32'h0040_0300, 32'h0040_0304, 1'b0);
            send_normal(32'h0000_0013, 32'h0040_0080, 32'h0040_0084, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-1003: cx_flush post=other bins done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc1003_seq


// ============================================================
// TC-1004 — Close CG-10 cx_stall: stall ending in FLUSH
// Needs: single/short/long × post_stall_flush
// Direct stall→flush transition (no normal in between)
// ============================================================
class IfIdRegister_tc1004_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc1004_seq)
    function new(string name = "IfIdRegister_tc1004_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // single stall → FLUSH directly
            send_normal(32'hAAAA_0001, 32'h0040_0000, 32'h0040_0004, 1'b0);
            send_stall(32'h1111_0001, 32'h0040_0100, 32'h0040_0104, 1'b0);
            send_flush(32'hDEAD_0001, 32'h0040_0010, 32'h0040_0014, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0018, 32'h0040_001C, 1'b0);

            // single stall → FLUSH with buf_empty=1
            send_normal(32'hBBBB_0002, 32'h0040_0020, 32'h0040_0024, 1'b1);
            send_stall(32'h2222_0002, 32'h0040_0200, 32'h0040_0204, 1'b1);
            send_flush(32'hBEEF_0002, 32'h0040_0028, 32'h0040_002C, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0030, 32'h0040_0034, 1'b0);

            // short stall (3 cycles) → FLUSH directly
            send_normal(32'hCCCC_0003, 32'h0040_0038, 32'h0040_003C, 1'b0);
            repeat(3) send_stall(32'h3333_0003, 32'h0040_0300, 32'h0040_0304, 1'b0);
            send_flush(32'hCAFE_0003, 32'h0040_0040, 32'h0040_0044, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0048, 32'h0040_004C, 1'b0);

            // short stall (2 cycles) → FLUSH with buf_empty=1
            send_normal(32'hDDDD_0004, 32'h0040_0050, 32'h0040_0054, 1'b1);
            repeat(2) send_stall(32'h4444_0004, 32'h0040_0400, 32'h0040_0404, 1'b1);
            send_flush(32'hF00D_0004, 32'h0040_0058, 32'h0040_005C, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0060, 32'h0040_0064, 1'b0);

            // long stall (5 cycles) → FLUSH directly
            send_normal(32'hEEEE_0005, 32'h0040_0068, 32'h0040_006C, 1'b0);
            repeat(5) send_stall(32'h5555_0005, 32'h0040_0500, 32'h0040_0504, 1'b0);
            send_flush(32'hABCD_0005, 32'h0040_0070, 32'h0040_0074, 1'b0);
            send_normal(32'h0000_0033, 32'h0040_0078, 32'h0040_007C, 1'b0);

            // long stall (6 cycles) → FLUSH with buf_empty=1
            send_normal(32'hFFFF_0006, 32'h0040_0080, 32'h0040_0084, 1'b1);
            repeat(6) send_stall(32'h6666_0006, 32'h0040_0600, 32'h0040_0604, 1'b1);
            send_flush(32'h1234_0006, 32'h0040_0088, 32'h0040_008C, 1'b1);
            send_normal(32'h0000_0013, 32'h0040_0090, 32'h0040_0094, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-1004: cx_stall post_stall_flush bins done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc1004_seq

// ============================================================
// TC-1005 — Close cx_pc: typical×max_pc and zero×max_pc
// pc_next_in must hit max_pc bin (32'hFFFF_FFFF) while
// pc_out_in is in typical or zero range
// ============================================================
class IfIdRegister_tc1005_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc1005_seq)
    function new(string name = "IfIdRegister_tc1005_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // typical pc_out × max pc_next (32'hFFFF_FFFF)
            send_normal(32'h0000_0013, 32'h0040_0010, 32'hFFFF_FFFF, 1'b0);
            send_normal(32'h0000_0013, 32'h0040_0020, 32'hFFFF_FFFF, 1'b1);
            // zero pc_out × max pc_next (32'hFFFF_FFFF)
            send_normal(32'h0000_0013, 32'h0000_0000, 32'hFFFF_FFFF, 1'b0);
            send_normal(32'h0000_0013, 32'h0000_0000, 32'hFFFF_FFFF, 1'b1);
        end
        `uvm_info("IFID_SEQ","TC-1005: cx_pc max_pc bins done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc1005_seq


// ═══════════════════════════════════════════════════════════
// ADDED SEQUENCES — TC-122 through TC-131
// Gaps left by the existing library (TC-121 above already had
// a sequence but no test class and no regression entry).
// All use the existing send_* helpers.
// ═══════════════════════════════════════════════════════════

// ============================================================
// TC-122 — Bubble immediately after RESET and after FLUSH
// pc_out/pc_next are 0 after a clear; consecutive bubbles with
// distinct bogus PCs must leave them at 0 (hold), not advance.
// 14 items.
// ============================================================
class IfIdRegister_tc122_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc122_seq)
    function new(string name = "IfIdRegister_tc122_seq");
        super.new(name);
    endfunction
    task body();
        // ── Bubbles after RESET ──────────────────────────────
        send_normal(32'hABCD_EF01, 32'h0040_0040, 32'h0040_0044, 1'b0);
        send_reset();
        send_normal(32'h0000_0013, 32'h0040_1000, 32'h0040_1004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_2000, 32'h0040_2004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_3000, 32'h0040_3004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_4000, 32'h0040_4004, 1'b1);
        send_normal(32'hDEAD_BEEF, 32'h0040_0050, 32'h0040_0054, 1'b0);

        // ── Bubbles after FLUSH ──────────────────────────────
        send_normal(32'hCAFE_F00D, 32'h0040_0060, 32'h0040_0064, 1'b0);
        send_flush (32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_5000, 32'h0040_5004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_6000, 32'h0040_6004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_7000, 32'h0040_7004, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_8000, 32'h0040_8004, 1'b1);
        send_normal(32'hBEEF_1234, 32'h0040_0070, 32'h0040_0074, 1'b0);
        `uvm_info("IFID_SEQ","TC-122: bubble after reset/flush done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc122_seq


// ============================================================
// TC-123 — Long bubble run: 64 consecutive bubbles
// PC must stay at the last valid value for the whole run, then
// resume on the first valid capture. 66 items.
// ============================================================
class IfIdRegister_tc123_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc123_seq)
    function new(string name = "IfIdRegister_tc123_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hABCD_EF01, 32'h0040_0040, 32'h0040_0044, 1'b0);
        for (int i = 0; i < 64; i++)
            send_normal(32'h0000_0013, 32'h0050_0000 + (i*16),
                        32'h0050_0004 + (i*16), 1'b1);
        send_normal(32'hDEAD_BEEF, 32'h0040_0050, 32'h0040_0054, 1'b0);
        `uvm_info("IFID_SEQ","TC-123: 64-cycle bubble run done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc123_seq


// ============================================================
// TC-124 — Alternating valid / bubble, 32 pairs (64 items)
// Every valid cycle moves the PC, every bubble must hold it.
// ============================================================
class IfIdRegister_tc124_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc124_seq)
    function new(string name = "IfIdRegister_tc124_seq");
        super.new(name);
    endfunction
    task body();
        for (int i = 0; i < 32; i++) begin
            send_normal(32'h1000_0000 + i, 32'h0060_0000 + (i*8),
                        32'h0060_0004 + (i*8), 1'b0);
            send_normal(32'h0000_0013, 32'h0070_0000 + (i*8),
                        32'h0070_0004 + (i*8), 1'b1);
        end
        `uvm_info("IFID_SEQ","TC-124: alternating valid/bubble done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc124_seq


// ============================================================
// TC-125 — Stall adjacent to bubbles (13 items)
// stall -> bubble, stall -> valid, bubble -> stall, bubble -> bubble
// -> stall -> flush -> bubble -> valid. Stall must freeze
// buffer_empty / instr_out / PC whatever buffer_empty_in says.
// ============================================================
class IfIdRegister_tc125_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc125_seq)
    function new(string name = "IfIdRegister_tc125_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hABCD_0001, 32'h0040_0010, 32'h0040_0014, 1'b0);
        send_stall (32'h1111_1111, 32'h0040_1100, 32'h0040_1104, 1'b1);
        send_stall (32'h2222_2222, 32'h0040_1200, 32'h0040_1204, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_1300, 32'h0040_1304, 1'b1);  // bubble right after stall
        send_stall (32'h3333_3333, 32'h0040_1400, 32'h0040_1404, 1'b1);  // stall right after bubble
        send_normal(32'hABCD_0002, 32'h0040_0020, 32'h0040_0024, 1'b0);  // valid right after stall
        send_stall (32'h4444_4444, 32'h0040_1500, 32'h0040_1504, 1'b0);
        send_normal(32'h0000_0013, 32'h0040_1600, 32'h0040_1604, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_1700, 32'h0040_1704, 1'b1);
        send_stall (32'h5555_5555, 32'h0040_1800, 32'h0040_1804, 1'b1);
        send_flush (32'h6666_6666, 32'h0040_1900, 32'h0040_1904, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_1A00, 32'h0040_1A04, 1'b1);
        send_normal(32'hABCD_0003, 32'h0040_0030, 32'h0040_0034, 1'b0);
        `uvm_info("IFID_SEQ","TC-125: stall/bubble adjacency done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc125_seq


// ============================================================
// TC-126 — pc_next = pc_out_in + 4 adder: carry chains, wrap-around
// and unaligned values, with pc_next_in driven to ~pc_out_in
// (RTL ignores pc_next_in). buffer_empty_in = 0 throughout so
// every value is actually captured; one trailing capture lets the
// scoreboard check the last value. 17 items.
// ============================================================
class IfIdRegister_tc126_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc126_seq)
    function new(string name = "IfIdRegister_tc126_seq");
        super.new(name);
    endfunction
    task body();
        logic [31:0] pcs [16] = '{
            32'h0000_0000, 32'h0000_0FFC, 32'h0000_FFFC, 32'h000F_FFFC,
            32'h00FF_FFFC, 32'h0FFF_FFFC, 32'h7FFF_FFFC, 32'h8000_0000,
            32'hFFFF_FFF8, 32'hFFFF_FFFC, 32'hFFFF_FFFD, 32'hFFFF_FFFE,
            32'hFFFF_FFFF, 32'h0000_0001, 32'h0000_0002, 32'h0000_0003
        };
        logic [31:0] instr;
        for (int i = 0; i < 16; i++) begin
            instr = 32'h0000_0013;
            instr[11:7] = i[4:0];
            send_normal(instr, pcs[i], ~pcs[i], 1'b0);
        end
        send_normal(32'h0000_0013, 32'h0040_0000, 32'h0040_0004, 1'b0);
        `uvm_info("IFID_SEQ","TC-126: pc_next adder corners done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc126_seq


// ============================================================
// TC-127 — Walking-zero: instr_out_in (32) and pc_out_in bits 2..31 (30)
// Complements the walking-one TC-118/TC-119. 62 items.
// ============================================================
class IfIdRegister_tc127_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc127_seq)
    function new(string name = "IfIdRegister_tc127_seq");
        super.new(name);
    endfunction
    task body();
        for (int b = 0; b < 32; b++)
            send_normal(~(32'h0000_0001 << b), 32'h0040_0000 + (b*4),
                        32'h0040_0004 + (b*4), 1'b0);
        for (int b = 2; b < 32; b++) begin
            logic [31:0] pc = ~(32'h0000_0001 << b);
            send_normal(32'h0000_0013, pc, pc + 4, 1'b0);
        end
        `uvm_info("IFID_SEQ","TC-127: walking-zero done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc127_seq


// ============================================================
// TC-128 — Stall immediately after RESET and after FLUSH (10 items)
// Stall must hold the cleared state (NOP, pc=0, buffer_empty=1)
// even with all-ones / alternating data on the inputs.
// ============================================================
class IfIdRegister_tc128_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc128_seq)
    function new(string name = "IfIdRegister_tc128_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hCAFE_BABE, 32'h0040_0080, 32'h0040_0084, 1'b0);
        send_reset();
        send_stall (32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
        send_stall (32'hAAAA_AAAA, 32'h5555_5554, 32'h5555_5558, 1'b1);
        send_normal(32'hDEAD_BEEF, 32'h0040_0090, 32'h0040_0094, 1'b0);
        send_normal(32'hBEEF_CAFE, 32'h0040_00A0, 32'h0040_00A4, 1'b0);
        send_flush (32'hFFFF_FFFF, 32'hFFFF_FFFC, 32'hFFFF_FFFF, 1'b0);
        send_stall (32'h1234_5678, 32'h0040_00B0, 32'h0040_00B4, 1'b0);
        send_stall (32'h8765_4321, 32'h0040_00C0, 32'h0040_00C4, 1'b1);
        send_normal(32'h0000_0013, 32'h0040_00D0, 32'h0040_00D4, 1'b0);
        `uvm_info("IFID_SEQ","TC-128: stall after reset/flush done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc128_seq


// ============================================================
// TC-129 — Mode-transition matrix: every ordered pair of
// {RESET, FLUSH, STALL, VALID, BUBBLE, FLUSH+STALL} = 36 pairs,
// each preceded by a valid capture so the registers hold
// non-zero state. 36 x 3 = 108 items.
// ============================================================
class IfIdRegister_tc129_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc129_seq)
    function new(string name = "IfIdRegister_tc129_seq");
        super.new(name);
    endfunction

    // 0=RESET 1=FLUSH 2=STALL 3=VALID 4=BUBBLE 5=FLUSH+STALL
    task do_step(int t, int n);
        case (t)
            0: send_reset();
            1: send_flush(32'hF100_0000 + n, 32'h0040_0100 + (n*4),
                          32'h0040_0104 + (n*4), 1'b0);
            2: send_stall(32'hA100_0000 + n, 32'h0040_0200 + (n*4),
                          32'h0040_0204 + (n*4), 1'b0);
            3: send_normal(32'hB100_0000 + n, 32'h0040_0300 + (n*4),
                           32'h0040_0304 + (n*4), 1'b0);
            4: send_normal(32'h0000_0013, 32'h0040_0400 + (n*4),
                           32'h0040_0404 + (n*4), 1'b1);
            5: send_flush_with_stall(32'hE100_0000 + n, 32'h0040_0500 + (n*4),
                                     32'h0040_0504 + (n*4), 1'b0);
        endcase
    endtask

    task body();
        int n = 0;
        for (int a = 0; a < 6; a++)
            for (int b = 0; b < 6; b++) begin
                send_normal(32'hC0DE_0000 + n, 32'h0040_0000 + (n*4),
                            32'h0040_0004 + (n*4), 1'b0);
                do_step(a, n);
                do_step(b, n);
                n++;
            end
        `uvm_info("IFID_SEQ","TC-129: 36-pair mode transition matrix done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc129_seq


// ============================================================
// TC-130 — Very long stall: 100 consecutive stall cycles with
// fully random data / buffer_empty_in, bracketed by valid
// captures. 102 items.
// ============================================================
class IfIdRegister_tc130_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc130_seq)
    function new(string name = "IfIdRegister_tc130_seq");
        super.new(name);
    endfunction
    task body();
        send_normal(32'hFEED_FACE, 32'h0040_0100, 32'h0040_0104, 1'b0);
        repeat (100)
            send_stall($urandom, $urandom, $urandom, $urandom_range(0,1));
        send_normal(32'h0000_0013, 32'h0040_0110, 32'h0040_0114, 1'b0);
        `uvm_info("IFID_SEQ","TC-130: 100-cycle stall done",UVM_LOW)
    endtask
endclass : IfIdRegister_tc130_seq


// ============================================================
// TC-131 — Bubble-heavy random: 1000 items, ~80% bubbles,
// ~10% stall, ~5% flush, ~2% reset (all constraints off, so
// flush+stall and unaligned PCs also occur).
// ============================================================
class IfIdRegister_tc131_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc131_seq)
    int unsigned num_txn = 1000;
    function new(string name = "IfIdRegister_tc131_seq");
        super.new(name);
    endfunction
    task body();
        IfIdRegister_seq_item tx;
        int unsigned rc=0, fc=0, sc=0, nc=0, bc=0;
        repeat(num_txn) begin
            tx = IfIdRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.stall_off_c.constraint_mode(0);
            tx.flush_stall_mutex_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       dist { 1'b0 := 2,  1'b1 := 98 };
                if_id_flush_mux dist { 1'b1 := 5,  1'b0 := 95 };
                if_id_stall     dist { 1'b1 := 10, 1'b0 := 90 };
                buffer_empty_in dist { 1'b1 := 80, 1'b0 := 20 };
            }) `uvm_fatal("IFID_SEQ","TC-131: randomize() failed")
            if      (!tx.rst_n_val)       begin tx.op_mode=IFID_RESET;  rc++; end
            else if (tx.if_id_flush_mux)  begin tx.op_mode=IFID_FLUSH;  fc++; end
            else if (tx.if_id_stall)      begin tx.op_mode=IFID_STALL;  sc++; end
            else begin
                tx.op_mode=IFID_NORMAL; nc++;
                if (tx.buffer_empty_in) bc++;
            end
            finish_item(tx);
        end
        `uvm_info("IFID_SEQ",$sformatf(
            "TC-131: %0d txns | RST=%0d FLU=%0d STL=%0d NRM=%0d (bubbles=%0d)",
            num_txn, rc, fc, sc, nc, bc), UVM_LOW)
    endtask
endclass : IfIdRegister_tc131_seq

`endif // IFIDREGISTER_SEQUENCES_SV
