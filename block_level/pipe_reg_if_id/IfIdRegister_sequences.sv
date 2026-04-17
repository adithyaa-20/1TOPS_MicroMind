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
//   3. !if_id_stall     → capture all inputs on posedge clk
//   (else stall)        → hold previous outputs unchanged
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
// TC-201 — Full random: 5000 vectors, flush=0, stall=0, rst_n=1
// ============================================================
class IfIdRegister_tc201_seq extends IfIdRegister_base_seq;
    `uvm_object_utils(IfIdRegister_tc201_seq)
    int unsigned num_txn = 5000;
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
    int unsigned num_txn   = 5000;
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
    int unsigned num_txn = 1000;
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
                rst_n_val       dist { 1'b0 := 10, 1'b1 := 90 };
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
        repeat(3) send_reset(.flush_val(1'b1));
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
    int unsigned bounce_cycles = 5;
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
    int unsigned num_txn = 1000;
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
    int unsigned num_cycles = 2000;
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
        repeat(5) begin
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

`endif // IFIDREGISTER_SEQUENCES_SV
