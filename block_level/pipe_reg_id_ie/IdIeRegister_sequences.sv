`ifndef IDIEREGSITER_SEQUENCES_SV
`define IDIEREGSITER_SEQUENCES_SV

// ============================================================
// FILE    : IdIeRegister_sequences.sv
// DUT     : IdIeRegister
// PURPOSE : Complete sequence library — every test case from
//           the verification plan Sections 5.1–5.7.
//
// Hierarchy:
//   IdIeRegister_base_seq          — helpers send_normal /
//                                    send_flush / send_reset
//     ├─ IdIeRegister_sanity_seq        TC-001
//     ├─ IdIeRegister_tc101_seq  ..     TC-101 to TC-120
//     ├─ IdIeRegister_tc201_seq  ..     TC-201 to TC-202
//     ├─ IdIeRegister_tc301_seq  ..     TC-301 to TC-305
//     ├─ IdIeRegister_tc401_seq  ..     TC-401 to TC-408
//     ├─ IdIeRegister_tc501_seq  ..     TC-501 to TC-504
//     └─ IdIeRegister_tc601_seq  ..     TC-601 to TC-603
//
// Field names match IdIeRegister_seq_item exactly.
// Constraint disable pattern:
//   tx.<name>.constraint_mode(0) before randomize()
// ============================================================


// ============================================================
// BASE SEQUENCE — common helpers
// ============================================================
class IdIeRegister_base_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_base_seq)

    function new(string name = "IdIeRegister_base_seq");
        super.new(name);
    endfunction

    // ----------------------------------------------------------
    // send_normal : rst_n=1, flush=0, all 14 data fields explicit
    // ----------------------------------------------------------
    protected task send_normal(
        input logic [6:0]  opc,
        input logic [2:0]  f3,
        input logic [2:0]  rsrc,
        input logic [5:0]  ac,
        input logic        mw,
        input logic        mr,
        input logic        asrc,
        input logic        rw,
        input logic [31:0] rd1,
        input logic [31:0] rd2,
        input logic [4:0]  rddst,
        input logic [31:0] pc,
        input logic [31:0] imm,
        input logic [31:0] pcn
    );
        IdIeRegister_seq_item tx;
        tx = IdIeRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.valid_opcode_c.constraint_mode(0);
        tx.valid_result_src_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val     == 1'b1;
            id_ie_flush   == 1'b0;
            op_code_id    == opc;
            fn_3_id       == f3;
            result_src_id == rsrc;
            alu_ctrl_id   == ac;
            mem_wr_id     == mw;
            mem_r_id      == mr;
            alu_src_id    == asrc;
            reg_wr_id     == rw;
            rd_1_id       == rd1;
            rd_2_id       == rd2;
            rd_id         == rddst;
            pc_out_id     == pc;
            imm_ex_id     == imm;
            pc_next_id    == pcn;
        }) `uvm_fatal("IDIE_SEQ","send_normal: randomize() failed")
        tx.op_mode = MODE_NORMAL;
        finish_item(tx);
    endtask

    // ----------------------------------------------------------
    // send_flush : rst_n=1, flush=1, data inputs as supplied
    //   Data is present so scoreboard can confirm no leakage.
    // ----------------------------------------------------------
    protected task send_flush(
        input logic [6:0]  opc   = 7'b011_0011,
        input logic [31:0] rd1   = 32'hDEAD_BEEF,
        input logic [31:0] rd2   = 32'hCAFE_BABE,
        input logic [4:0]  rddst = 5'd10,
        input logic        rw    = 1'b1,
        input logic        mw    = 1'b0
    );
        IdIeRegister_seq_item tx;
        tx = IdIeRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.valid_opcode_c.constraint_mode(0);
        tx.valid_result_src_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val   == 1'b1;
            id_ie_flush == 1'b1;
            op_code_id  == opc;
            rd_1_id     == rd1;
            rd_2_id     == rd2;
            rd_id       == rddst;
            reg_wr_id   == rw;
            mem_wr_id   == mw;
        }) `uvm_fatal("IDIE_SEQ","send_flush: randomize() failed")
        tx.op_mode = MODE_FLUSH;
        finish_item(tx);
    endtask

    // ----------------------------------------------------------
    // send_reset : drives rst_n_val=0 (async reset)
    //   flush_val allows TC-404 simultaneous test.
    // ----------------------------------------------------------
    protected task send_reset(input logic flush_val = 1'b0);
        IdIeRegister_seq_item tx;
        tx = IdIeRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.valid_opcode_c.constraint_mode(0);
        tx.valid_result_src_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val   == 1'b0;
            id_ie_flush == flush_val;
        }) `uvm_fatal("IDIE_SEQ","send_reset: randomize() failed")
        tx.op_mode = MODE_RESET;
        finish_item(tx);
    endtask

    virtual task body();
        `uvm_fatal("IDIE_SEQ","body() must be overridden")
    endtask

endclass : IdIeRegister_base_seq


// ============================================================
// TC-001 — SANITY
// Power-on reset then one known-pattern capture on all 14 fields
// ============================================================
class IdIeRegister_sanity_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_sanity_seq)

    function new(string name = "IdIeRegister_sanity_seq");
        super.new(name);
    endfunction

    task body();
        // Hold reset for 5 cycles
        repeat(5) send_reset();
        // One normal capture — distinct pattern on every field
        send_normal(
            7'b011_0011,    // op_code_id : R-type
            3'b000,         // fn_3_id    : ADD/SUB
            3'b000,         // result_src_id : ALU result
            6'h00,          // alu_ctrl_id : ADD
            1'b0,           // mem_wr_id
            1'b0,           // mem_r_id
            1'b0,           // alu_src_id : reg source
            1'b1,           // reg_wr_id
            32'hA5A5_A5A5,  // rd_1_id
            32'h5A5A_5A5A,  // rd_2_id
            5'd5,           // rd_id : x5
            32'h0040_0000,  // pc_out_id
            32'h0000_0000,  // imm_ex_id
            32'h0040_0004   // pc_next_id : PC+4
        );
    endtask

endclass : IdIeRegister_sanity_seq


// ============================================================
// TC-101 — Async reset mid-cycle
// Pre-load non-zero value, assert rst_n=0 between edges,
// verify all 14 outputs clear immediately.
// ============================================================
class IdIeRegister_tc101_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc101_seq)

    function new(string name = "IdIeRegister_tc101_seq");
        super.new(name);
    endfunction

    task body();
        // Pre-load non-zero state
        send_normal(7'b011_0011,3'b000,3'b000,6'h01,
                    1'b1,1'b0,1'b0,1'b1,
                    32'hDEAD_BEEF,32'hCAFE_BABE,
                    5'd10,32'h0040_0010,32'hFFFF_F000,32'h0040_0014);
        // Assert async reset mid-cycle (driver handles timing)
        send_reset();
        // First post-reset edge — must capture correctly
        send_normal(7'b000_0011,3'b010,3'b001,6'h00,
                    1'b0,1'b1,1'b0,1'b1,
                    32'h1234_5678,32'h0000_0000,
                    5'd3,32'h0040_0020,32'h0000_0010,32'h0040_0024);
    endtask

endclass : IdIeRegister_tc101_seq


// ============================================================
// TC-102 — Reset coincident with rising clock edge
// ============================================================
class IdIeRegister_tc102_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc102_seq)

    function new(string name = "IdIeRegister_tc102_seq");
        super.new(name);
    endfunction

    task body();
        // Pre-load non-zero state
        send_normal(7'b011_0011,3'b001,3'b000,6'h05,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hAAAA_AAAA,32'h5555_5555,
                    5'd7,32'h0040_0004,32'h0,32'h0040_0008);
        // Reset at posedge (driver applies rst_n=0 at edge)
        send_reset();
    endtask

endclass : IdIeRegister_tc102_seq


// ============================================================
// TC-103 — Synchronous flush, all inputs non-zero
// ============================================================
class IdIeRegister_tc103_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc103_seq)

    function new(string name = "IdIeRegister_tc103_seq");
        super.new(name);
    endfunction

    task body();
        send_flush(7'h7F,32'hFFFF_FFFF,32'hFFFF_FFFF,5'h1F,1'b1,1'b1);
    endtask

endclass : IdIeRegister_tc103_seq


// ============================================================
// TC-104 — Flush with valid instruction; outputs must be 0
// ============================================================
class IdIeRegister_tc104_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc104_seq)

    function new(string name = "IdIeRegister_tc104_seq");
        super.new(name);
    endfunction

    task body();
        send_flush(7'b011_0011,32'hBEEF_CAFE,32'h1234_5678,5'd15,1'b1,1'b0);
    endtask

endclass : IdIeRegister_tc104_seq


// ============================================================
// TC-105 — Normal capture, all 8 control fields verified
// ============================================================
class IdIeRegister_tc105_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc105_seq)

    function new(string name = "IdIeRegister_tc105_seq");
        super.new(name);
    endfunction

    task body();
        // Pattern A
        send_normal(7'b011_0011,3'b101,3'b000,6'h2A,
                    1'b1,1'b0,1'b1,1'b1,
                    32'h1234_5678,32'h9ABC_DEF0,
                    5'd15,32'h0040_0020,32'hFFFF_F800,32'h0040_0024);
        // Pattern B — alternate control bit values
        send_normal(7'b000_0011,3'b010,3'b001,6'h00,
                    1'b0,1'b1,1'b0,1'b1,
                    32'hA1B2_C3D4,32'hE5F6_0718,
                    5'd7,32'h0040_0040,32'h0000_03FF,32'h0040_0044);
    endtask

endclass : IdIeRegister_tc105_seq


// ============================================================
// TC-106 — rd_1_id = 32'hFFFF_FFFF (all ones)
// ============================================================
class IdIeRegister_tc106_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc106_seq)

    function new(string name = "IdIeRegister_tc106_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hFFFF_FFFF,32'h0000_0000,
                    5'd1,32'h0040_0000,32'h0,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc106_seq


// ============================================================
// TC-107 — rd_2_id = 32'h0000_0000 (all zeros)
// ============================================================
class IdIeRegister_tc107_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc107_seq)

    function new(string name = "IdIeRegister_tc107_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hABCD_ABCD,32'h0000_0000,
                    5'd2,32'h0040_0008,32'h0,32'h0040_000C);
    endtask

endclass : IdIeRegister_tc107_seq


// ============================================================
// TC-108 — pc_out_id = typical mid-range value
// ============================================================
class IdIeRegister_tc108_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc108_seq)

    function new(string name = "IdIeRegister_tc108_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b110_1111,3'b000,3'b010,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'h0,32'h0,
                    5'd0,32'h0040_0010,32'h0000_0008,32'h0040_0014);
    endtask

endclass : IdIeRegister_tc108_seq


// ============================================================
// TC-109 — imm_ex_id = 32'hFFFF_F800 (sign-extended negative)
// ============================================================
class IdIeRegister_tc109_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc109_seq)

    function new(string name = "IdIeRegister_tc109_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b1,1'b1,
                    32'h0000_0005,32'h0000_0000,
                    5'd3,32'h0040_0020,32'hFFFF_F800,32'h0040_0024);
    endtask

endclass : IdIeRegister_tc109_seq


// ============================================================
// TC-110 — pc_next_id verified explicitly
// ============================================================
class IdIeRegister_tc110_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc110_seq)

    function new(string name = "IdIeRegister_tc110_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b110_1111,3'b000,3'b010,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'h0,32'h0,
                    5'd0,32'h0040_0010,32'h0,32'h0040_0014);
    endtask

endclass : IdIeRegister_tc110_seq


// ============================================================
// TC-111 — rd_id sweep: all 32 register addresses (0..31)
// ============================================================
class IdIeRegister_tc111_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc111_seq)

    function new(string name = "IdIeRegister_tc111_seq");
        super.new(name);
    endfunction

    task body();
        for (int i = 0; i < 32; i++) begin
            send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b0,1'b1,
                        32'hAAAA_AAAA,32'h5555_5555,
                        i[4:0],
                        32'h0040_0000 + (i*4),
                        32'h0,
                        32'h0040_0004 + (i*4));
        end
    endtask

endclass : IdIeRegister_tc111_seq


// ============================================================
// TC-112 — Single-cycle latency: pattern A → B → C
//          Scoreboard verifies output[N+1] matches input[N]
// ============================================================
class IdIeRegister_tc112_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc112_seq)

    function new(string name = "IdIeRegister_tc112_seq");
        super.new(name);
    endfunction

    task body();
        // Pattern A
        send_normal(7'b011_0011,3'b000,3'b000,6'h01,
                    1'b1,1'b0,1'b0,1'b1,
                    32'hAAAA_0000,32'h5555_FFFF,
                    5'd4,32'h0040_0000,32'h0,32'h0040_0004);
        // Pattern B
        send_normal(7'b001_0011,3'b001,3'b000,6'h05,
                    1'b0,1'b0,1'b1,1'b1,
                    32'hBBBB_0000,32'h4444_0000,
                    5'd5,32'h0040_0004,32'h0000_03FF,32'h0040_0008);
        // Pattern C — gives scoreboard the N+2 check for B
        send_normal(7'b000_0011,3'b010,3'b001,6'h00,
                    1'b0,1'b1,1'b0,1'b1,
                    32'hCCCC_0000,32'h3333_0000,
                    5'd6,32'h0040_0008,32'h0000_0020,32'h0040_000C);
    endtask

endclass : IdIeRegister_tc112_seq


// ============================================================
// TC-113 — Flush → Normal transition
// ============================================================
class IdIeRegister_tc113_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc113_seq)

    function new(string name = "IdIeRegister_tc113_seq");
        super.new(name);
    endfunction

    task body();
        // Flush with non-zero data to prove no leakage
        send_flush(7'b011_0011,32'hFACE_FACE,32'hBEEF_BEEF,5'd12,1'b1,1'b0);
        // Immediate post-flush normal capture
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b1,1'b1,
                    32'h1234_5678,32'h0,
                    5'd6,32'h0040_0010,32'h0000_07FF,32'h0040_0014);
        // Second normal — confirms no residual flush effect
        send_normal(7'b011_0011,3'b010,3'b000,6'h08,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hDEAD_0000,32'hBEEF_0000,
                    5'd8,32'h0040_0014,32'h0,32'h0040_0018);
    endtask

endclass : IdIeRegister_tc113_seq


// ============================================================
// TC-114 — Reset deassert → Normal capture
// ============================================================
class IdIeRegister_tc114_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc114_seq)

    function new(string name = "IdIeRegister_tc114_seq");
        super.new(name);
    endfunction

    task body();
        send_reset();
        send_normal(7'b011_0011,3'b010,3'b000,6'h08,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hDEAD_0000,32'hBEEF_0000,
                    5'd8,32'h0040_0020,32'h0,32'h0040_0024);
    endtask

endclass : IdIeRegister_tc114_seq


// ============================================================
// TC-115 — mem_wr and mem_r forwarded independently
// ============================================================
class IdIeRegister_tc115_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc115_seq)

    function new(string name = "IdIeRegister_tc115_seq");
        super.new(name);
    endfunction

    task body();
        // STORE: mem_wr=1, mem_r=0, reg_wr=0
        send_normal(7'b010_0011,3'b010,3'b000,6'h00,
                    1'b1,1'b0,1'b0,1'b0,
                    32'hAAAA_AAAA,32'h5555_5555,
                    5'd0,32'h0040_0010,32'h0,32'h0040_0014);
        // LOAD: mem_wr=0, mem_r=1, reg_wr=1
        send_normal(7'b000_0011,3'b010,3'b001,6'h00,
                    1'b0,1'b1,1'b0,1'b1,
                    32'h1111_1111,32'h2222_2222,
                    5'd9,32'h0040_0014,32'h0,32'h0040_0018);
    endtask

endclass : IdIeRegister_tc115_seq


// ============================================================
// TC-116 — reg_wr=0 forwarded correctly for 4 cycles (BRANCH)
// ============================================================
class IdIeRegister_tc116_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc116_seq)

    function new(string name = "IdIeRegister_tc116_seq");
        super.new(name);
    endfunction

    task body();
        repeat(4)
            send_normal(7'b110_0011,3'b000,3'b000,6'h01,
                        1'b0,1'b0,1'b0,1'b0,
                        32'hCCCC_CCCC,32'hDDDD_DDDD,
                        5'd0,32'h0040_0010,32'h0,32'h0040_0014);
    endtask

endclass : IdIeRegister_tc116_seq


// ============================================================
// TC-117 — Walking-one on rd_1_id (32 cycles)
// ============================================================
class IdIeRegister_tc117_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc117_seq)

    function new(string name = "IdIeRegister_tc117_seq");
        super.new(name);
    endfunction

    task body();
        for (int b = 0; b < 32; b++)
            send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b0,1'b1,
                        (32'h0000_0001 << b),32'h0,
                        5'd1,32'h0040_0000,32'h0,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc117_seq


// ============================================================
// TC-118 — Walking-one on rd_2_id (32 cycles)
// ============================================================
class IdIeRegister_tc118_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc118_seq)

    function new(string name = "IdIeRegister_tc118_seq");
        super.new(name);
    endfunction

    task body();
        for (int b = 0; b < 32; b++)
            send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b0,1'b1,
                        32'h0,(32'h0000_0001 << b),
                        5'd2,32'h0040_0000,32'h0,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc118_seq


// ============================================================
// TC-119 — alu_ctrl sweep: all 64 values (0x00..0x3F)
// ============================================================
class IdIeRegister_tc119_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc119_seq)

    function new(string name = "IdIeRegister_tc119_seq");
        super.new(name);
    endfunction

    task body();
        for (int v = 0; v < 64; v++)
            send_normal(7'b011_0011,3'b000,3'b000,v[5:0],
                        1'b0,1'b0,1'b0,1'b1,
                        32'h0,32'h0,
                        5'd1,32'h0040_0000,32'h0,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc119_seq


// ============================================================
// TC-120 — Output stability between edges (3 idle cycles)
// ============================================================
class IdIeRegister_tc120_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc120_seq)

    function new(string name = "IdIeRegister_tc120_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hDEAD_BEEF,32'hCAFE_BABE,
                    5'd7,32'h0040_0000,32'h0,32'h0040_0004);
        repeat(3)
            send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b1,1'b0,
                        32'h0,32'h0,
                        5'd0,32'h0040_0004,32'h0,32'h0040_0008);
    endtask

endclass : IdIeRegister_tc120_seq


// ============================================================
// TC-201 — Full random: 5000 vectors, flush=0, rst_n=1
// ============================================================
class IdIeRegister_tc201_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc201_seq)
    int unsigned num_txn = 5000;

    function new(string name = "IdIeRegister_tc201_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b0;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-201: randomize() failed")
            tx.op_mode = MODE_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-201: %0d random NORMAL txns sent",num_txn),UVM_LOW)
    endtask

endclass : IdIeRegister_tc201_seq

// ============================================================ 
// TC-202 — Random with 50% flush injection (FIXED)
// ============================================================

class IdIeRegister_tc202_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc202_seq)

    int unsigned num_txn   = 5000;
    int unsigned flush_cnt = 0;

    function new(string name = "IdIeRegister_tc202_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;

        repeat(num_txn) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");

            start_item(tx);

            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);

            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     dist { 1'b1 := 10, 1'b0 := 90 };
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-202: randomize() failed")

            tx.op_mode = tx.id_ie_flush ? MODE_FLUSH : MODE_NORMAL;

            if (tx.id_ie_flush)
                flush_cnt++;

            finish_item(tx);
        end

        `uvm_info("IDIE_SEQ",
            $sformatf("TC-202: %0d txns, %0d flush events (~%0.1f%%)",
            num_txn, flush_cnt, (flush_cnt*100.0)/num_txn),
            UVM_LOW)
    endtask

endclass : IdIeRegister_tc202_seq


// ============================================================
// TC-301 — Back-to-back RV32IM instruction types
// ============================================================
class IdIeRegister_tc301_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc301_seq)

    function new(string name = "IdIeRegister_tc301_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        logic [6:0] opcodes[9] = '{
            7'b011_0011, 7'b001_0011, 7'b000_0011, 7'b010_0011,
            7'b110_0011, 7'b110_1111, 7'b110_0111,
            7'b011_0111, 7'b001_0111
        };
        foreach (opcodes[i]) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.valid_opcode_c.constraint_mode(0);
            tx.valid_result_src_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b0;
                op_code_id      == opcodes[i];
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-301: randomize() failed")
            tx.op_mode = MODE_NORMAL;
            finish_item(tx);
        end
    endtask

endclass : IdIeRegister_tc301_seq


// ============================================================
// TC-302 — Flush burst: 3–5 consecutive flush cycles then normal
// ============================================================
class IdIeRegister_tc302_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc302_seq)
    int unsigned burst_len;

    function new(string name = "IdIeRegister_tc302_seq");
        super.new(name);
        burst_len = 3;
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        burst_len = $urandom_range(3, 5);
        repeat(burst_len) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b1;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-302: flush randomize() failed")
            tx.op_mode = MODE_FLUSH;
            finish_item(tx);
        end
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hFACE_FACE,32'hBEEF_BEEF,
                    5'd10,32'h0040_0080,32'h0,32'h0040_0084);
        `uvm_info("IDIE_SEQ",$sformatf("TC-302: burst=%0d cycles",burst_len),UVM_LOW)
    endtask

endclass : IdIeRegister_tc302_seq


// ============================================================
// TC-303 — Reset+flush interplay: 1000 random vectors
//          ~10% reset, ~20% flush, ~70% normal
// ============================================================


class IdIeRegister_tc303_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc303_seq)

    int unsigned num_txn = 1000;

    function new(string name = "IdIeRegister_tc303_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;

        int unsigned rc = 0; // reset count
        int unsigned fc = 0; // flush count
        int unsigned nc = 0; // normal count

        repeat(num_txn) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");

            start_item(tx);

            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);

            if (!tx.randomize() with {
                rst_n_val       dist { 1'b0 := 10, 1'b1 := 90 };
                id_ie_flush     dist { 1'b1 := 20, 1'b0 := 80 };
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-303: randomize() failed")

            if (!tx.rst_n_val) begin
                tx.op_mode = MODE_RESET;
                rc++;
            end
            else if (tx.id_ie_flush) begin
                tx.op_mode = MODE_FLUSH;
                fc++;
            end
            else begin
                tx.op_mode = MODE_NORMAL;
                nc++;
            end

            finish_item(tx);
        end

        `uvm_info("IDIE_SEQ",
            $sformatf("TC-303: RST=%0d FLU=%0d NRM=%0d", rc, fc, nc),
            UVM_LOW)
    endtask


endclass : IdIeRegister_tc303_seq


// ============================================================
// TC-304 — Maximum data toggle (all bits invert every cycle)
// ============================================================
class IdIeRegister_tc304_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc304_seq)
    int unsigned num_cycles = 64;

    function new(string name = "IdIeRegister_tc304_seq");
        super.new(name);
    endfunction

    task body();
        logic [31:0] rd1 = 32'hAAAA_AAAA;
        logic [31:0] rd2 = 32'h5555_5555;
        repeat(num_cycles) begin
            send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b0,1'b1,
                        rd1,rd2,5'd1,32'h0040_0000,32'h0,32'h0040_0004);
            rd1 = ~rd1;
            rd2 = ~rd2;
        end
    endtask

endclass : IdIeRegister_tc304_seq


// ============================================================
// TC-305 — rd_id boundary weights (50% x0, 25% lo, 25% hi)
// ============================================================
class IdIeRegister_tc305_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc305_seq)
    int unsigned num_txn = 200;

    function new(string name = "IdIeRegister_tc305_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b0;
                rd_id           dist { 5'd0 := 50,
                                       [5'd1:5'd15]  := 25,
                                       [5'd16:5'd31] := 25 };
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-305: randomize() failed")
            tx.op_mode = MODE_NORMAL;
            finish_item(tx);
        end
    endtask

endclass : IdIeRegister_tc305_seq


// ============================================================
// TC-401 — All-zero data inputs (no stuck-at-1 check)
// ============================================================
class IdIeRegister_tc401_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc401_seq)

    function new(string name = "IdIeRegister_tc401_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b0,
                    32'h0,32'h0,5'd0,32'h0,32'h0,32'h0);
    endtask

endclass : IdIeRegister_tc401_seq


// ============================================================
// TC-402 — All-ones data inputs (no stuck-at-0 check)
// ============================================================
class IdIeRegister_tc402_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc402_seq)

    function new(string name = "IdIeRegister_tc402_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'h7F,3'h7,3'h6,6'h3F,
                    1'b1,1'b1,1'b1,1'b1,
                    32'hFFFF_FFFF,32'hFFFF_FFFF,
                    5'h1F,32'hFFFF_FFFC,32'hFFFF_FFFF,32'hFFFF_FFFF);
    endtask

endclass : IdIeRegister_tc402_seq


// ============================================================
// TC-403 — rst_n glitch: one-cycle pulse
// ============================================================
class IdIeRegister_tc403_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc403_seq)

    function new(string name = "IdIeRegister_tc403_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'hAAAA_5555,32'h5555_AAAA,
                    5'd5,32'h0040_0010,32'h0,32'h0040_0014);
        send_reset();
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b1,1'b1,
                    32'hAAAA_5555,32'h5555_AAAA,
                    5'd3,32'h0040_0010,32'h0,32'h0040_0014);
    endtask

endclass : IdIeRegister_tc403_seq


// ============================================================
// TC-404 — rst_n and id_ie_flush simultaneously
//          Reset must dominate
// ============================================================
class IdIeRegister_tc404_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc404_seq)

    function new(string name = "IdIeRegister_tc404_seq");
        super.new(name);
    endfunction

    task body();
        send_reset(.flush_val(1'b1));   // rst_n=0 AND flush=1
    endtask

endclass : IdIeRegister_tc404_seq


// ============================================================
// TC-405 — Flush on first cycle after reset deassert
// ============================================================
class IdIeRegister_tc405_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc405_seq)

    function new(string name = "IdIeRegister_tc405_seq");
        super.new(name);
    endfunction

    task body();
        send_reset();
        send_flush(7'b011_0011,32'hBEEF_CAFE,32'hDEAD_1234,5'd5,1'b1,1'b0);
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'h1234_5678,32'h9ABC_DEF0,
                    5'd4,32'h0040_0008,32'h0,32'h0040_000C);
    endtask

endclass : IdIeRegister_tc405_seq


// ============================================================
// TC-406 — Maximum rd_id = 5'b11111 (x31)
// ============================================================
class IdIeRegister_tc406_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc406_seq)

    function new(string name = "IdIeRegister_tc406_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b011_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'h1234_5678,32'h9ABC_DEF0,
                    5'b11111,32'h0040_0000,32'h0,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc406_seq


// ============================================================
// TC-407 — imm_ex_id = 32'h8000_0000 (most negative)
// ============================================================
class IdIeRegister_tc407_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc407_seq)

    function new(string name = "IdIeRegister_tc407_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b1,1'b1,
                    32'h0,32'h0,
                    5'd1,32'h0040_0000,32'h8000_0000,32'h0040_0004);
    endtask

endclass : IdIeRegister_tc407_seq


// ============================================================
// TC-408 — pc_out_id = 32'hFFFF_FFFC (max word-aligned)
// ============================================================
class IdIeRegister_tc408_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc408_seq)

    function new(string name = "IdIeRegister_tc408_seq");
        super.new(name);
    endfunction

    task body();
        send_normal(7'b110_1111,3'b000,3'b010,6'h00,
                    1'b0,1'b0,1'b0,1'b1,
                    32'h0,32'h0,
                    5'd0,32'hFFFF_FFFC,32'h0,32'hFFFF_FFFF);
    endtask

endclass : IdIeRegister_tc408_seq


// ============================================================
// TC-501 — rst_n deasserted, no clock for 3 cycles
// ============================================================
class IdIeRegister_tc501_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc501_seq)

    function new(string name = "IdIeRegister_tc501_seq");
        super.new(name);
    endfunction

    task body();
        repeat(3) send_reset();
        send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                    1'b0,1'b0,1'b0,1'b0,
                    32'h0,32'h0,5'd0,32'h0,32'h0,32'h4);
    endtask

endclass : IdIeRegister_tc501_seq


// ============================================================
// TC-502 — Permanent flush: 20 consecutive cycles
// ============================================================
class IdIeRegister_tc502_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc502_seq)
    int unsigned num_cycles = 20;

    function new(string name = "IdIeRegister_tc502_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        repeat(num_cycles) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b1;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-502: randomize() failed")
            tx.op_mode = MODE_FLUSH;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-502: %0d permanent flush cycles",num_cycles),UVM_LOW)
    endtask

endclass : IdIeRegister_tc502_seq


// ============================================================
// TC-503 — X-valued inputs (marker; driver injects X)
// ============================================================
class IdIeRegister_tc503_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc503_seq)

    function new(string name = "IdIeRegister_tc503_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        tx = IdIeRegister_seq_item::type_id::create("tx");
        start_item(tx);
        tx.rst_n_default_c.constraint_mode(0);
        tx.flush_off_c.constraint_mode(0);
        tx.pc_align_c.constraint_mode(0);
        if (!tx.randomize() with {
            rst_n_val       == 1'b1;
            id_ie_flush     == 1'b0;
            pc_out_id[1:0]  == 2'b00;
            pc_next_id[1:0] == 2'b00;
        }) `uvm_fatal("IDIE_SEQ","TC-503: randomize() failed")
        tx.op_mode = MODE_NORMAL;
        finish_item(tx);
    endtask

endclass : IdIeRegister_tc503_seq


// ============================================================
// TC-504 — rst_n bounce: 5 toggle cycles
// ============================================================
class IdIeRegister_tc504_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc504_seq)
    int unsigned bounce_cycles = 5;

    function new(string name = "IdIeRegister_tc504_seq");
        super.new(name);
    endfunction

    task body();
        repeat(bounce_cycles) begin
            send_reset();
            send_normal(7'b001_0011,3'b000,3'b000,6'h00,
                        1'b0,1'b0,1'b1,1'b1,
                        32'hCCCC_0000,32'h0,
                        5'd5,32'h0040_0000,32'h0,32'h0040_0004);
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-504: %0d bounce cycles done",bounce_cycles),UVM_LOW)
    endtask

endclass : IdIeRegister_tc504_seq


// ============================================================
// TC-601 — 1000 back-to-back captures, no gap
// ============================================================
class IdIeRegister_tc601_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc601_seq)
    int unsigned num_txn = 1000;

    function new(string name = "IdIeRegister_tc601_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        repeat(num_txn) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b0;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-601: randomize() failed")
            tx.op_mode = MODE_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-601: %0d back-to-back txns sent",num_txn),UVM_LOW)
    endtask

endclass : IdIeRegister_tc601_seq


// ============================================================
// TC-602 — Alternating flush/capture: 500 pairs
// ============================================================
class IdIeRegister_tc602_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc602_seq)
    int unsigned num_pairs = 500;

    function new(string name = "IdIeRegister_tc602_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_seq_item tx;
        repeat(num_pairs) begin
            // Flush cycle
            tx = IdIeRegister_seq_item::type_id::create("f");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b1;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-602 flush: randomize() failed")
            tx.op_mode = MODE_FLUSH;
            finish_item(tx);
            // Normal cycle
            tx = IdIeRegister_seq_item::type_id::create("n");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            tx.pc_align_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val       == 1'b1;
                id_ie_flush     == 1'b0;
                pc_out_id[1:0]  == 2'b00;
                pc_next_id[1:0] == 2'b00;
            }) `uvm_fatal("IDIE_SEQ","TC-602 normal: randomize() failed")
            tx.op_mode = MODE_NORMAL;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-602: %0d pairs sent",num_pairs),UVM_LOW)
    endtask

endclass : IdIeRegister_tc602_seq


// ============================================================
// TC-603 — Max toggle stress: 2000 cycles, all bits invert
// ============================================================
class IdIeRegister_tc603_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_tc603_seq)
    int unsigned num_cycles = 2000;

    function new(string name = "IdIeRegister_tc603_seq");
        super.new(name);
    endfunction

    task body();
        logic [31:0] rd1 = 32'hAAAA_AAAA;
        logic [31:0] rd2 = 32'h5555_5555;
        logic [5:0]  ac  = 6'h00;
        logic [6:0]  opc = 7'b011_0011;
        repeat(num_cycles) begin
            send_normal(opc,3'b000,3'b000,ac,
                        1'b0,1'b0,1'b0,1'b1,
                        rd1,rd2,5'd1,32'h0040_0000,32'h0,32'h0040_0004);
            rd1 = ~rd1;
            rd2 = ~rd2;
            ac  = ~ac;
            opc = (opc == 7'b011_0011) ? 7'b001_0011 : 7'b011_0011;
        end
        `uvm_info("IDIE_SEQ",$sformatf("TC-603: %0d toggle cycles sent",num_cycles),UVM_LOW)
    endtask

endclass : IdIeRegister_tc603_seq

// ============================================================
// TC-901 — Close CG-01 cx_rst_flush: rst_assert × flush_active
// rst_n=0 AND id_ie_flush=1 simultaneously
// ============================================================
class IdIeRegister_tc901_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc901_seq)
    function new(string name = "IdIeRegister_tc901_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b1;
            }) `uvm_fatal("IDIE_SEQ","TC-901: randomize() failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ","TC-901: rst_assert×flush_active done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc901_seq


// ============================================================
// TC-902 — Close CG-02 cx_mode_data: flush_mode × all_zero
// flush=1 with rd_1_id=0 AND rd_2_id=0
// ============================================================
class IdIeRegister_tc902_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc902_seq)
    function new(string name = "IdIeRegister_tc902_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b1;
                id_ie_flush == 1'b1;
                rd_1_id     == 32'h0;
                rd_2_id     == 32'h0;
            }) `uvm_fatal("IDIE_SEQ","TC-902: randomize() failed")
            tx.op_mode = MODE_FLUSH;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ","TC-902: flush_mode×all_zero done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc902_seq


// ============================================================
// TC-903 — Close CG-03 cx_rd_mode: all rd_id values × flush
//          and remaining rd_id values × reset
// ============================================================
class IdIeRegister_tc903_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc903_seq)
    function new(string name = "IdIeRegister_tc903_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        // All 32 rd_id values during FLUSH
        repeat(5) begin
            for (int r = 0; r < 32; r++) begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b1;
                    id_ie_flush == 1'b1;
                    rd_id       == r[4:0];
                }) `uvm_fatal("IDIE_SEQ","TC-903 flush: randomize() failed")
                tx.op_mode = MODE_FLUSH;
                finish_item(tx);
            end
        end
        // All 32 rd_id values during RESET
        repeat(5) begin
            for (int r = 0; r < 32; r++) begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b0;
                    id_ie_flush == 1'b0;
                    rd_id       == r[4:0];
                }) `uvm_fatal("IDIE_SEQ","TC-903 reset: randomize() failed")
                tx.op_mode = MODE_RESET;
                finish_item(tx);
            end
        end
        `uvm_info("IDIE_SEQ","TC-903: all rd_id×flush/reset done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc903_seq


// ============================================================
// TC-904 — Close CG-04 cx_alu_flush: all 64 alu_ctrl × flush=1
// ============================================================
class IdIeRegister_tc904_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc904_seq)
    function new(string name = "IdIeRegister_tc904_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(5) begin
            for (int a = 0; a < 64; a++) begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b1;
                    id_ie_flush == 1'b1;
                    alu_ctrl_id == a[5:0];
                }) `uvm_fatal("IDIE_SEQ","TC-904: randomize() failed")
                tx.op_mode = MODE_FLUSH;
                finish_item(tx);
            end
        end
        `uvm_info("IDIE_SEQ","TC-904: all alu_ctrl×flush done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc904_seq


// ============================================================
// TC-905 — Close CG-05 cx_rd1_rd2: lsb_set bins and
//          all_zero × [msb_set, all_ones]
// ============================================================
class IdIeRegister_tc905_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc905_seq)
    function new(string name = "IdIeRegister_tc905_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // lsb_set × lsb_set
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0001, 32'h0000_0001, 5'd1,
                32'h0040_0000, 32'h0000_0000, 32'h0040_0004);
            // lsb_set × all_zero
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0001, 32'h0000_0000, 5'd1,
                32'h0040_0004, 32'h0000_0000, 32'h0040_0008);
            // lsb_set × all_ones
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0001, 32'hFFFF_FFFF, 5'd1,
                32'h0040_0008, 32'h0000_0000, 32'h0040_000C);
            // lsb_set × msb_set
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0001, 32'h8000_0000, 5'd1,
                32'h0040_000C, 32'h0000_0000, 32'h0040_0010);
            // msb_set × lsb_set
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h8000_0000, 32'h0000_0001, 5'd2,
                32'h0040_0010, 32'h0000_0000, 32'h0040_0014);
            // all_ones × lsb_set
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'hFFFF_FFFF, 32'h0000_0001, 5'd3,
                32'h0040_0014, 32'h0000_0000, 32'h0040_0018);
            // all_zero × msb_set
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0000, 32'h8000_0000, 5'd4,
                32'h0040_0018, 32'h0000_0000, 32'h0040_001C);
            // all_zero × all_ones
            send_normal(7'h33, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0000_0000, 32'hFFFF_FFFF, 5'd5,
                32'h0040_001C, 32'h0000_0000, 32'h0040_0020);
        end
        `uvm_info("IDIE_SEQ","TC-905: lsb_set and all_zero cross bins done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc905_seq


// ============================================================
// TC-906 — Close CG-06 cx_pc: max_pc bins and missing crosses
// max_pc × *, typical × [max_pc,zero], zero × [typical,max_pc]
// ============================================================
class IdIeRegister_tc906_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc906_seq)
    function new(string name = "IdIeRegister_tc906_seq");
        super.new(name);
    endfunction
    task body();
        repeat(20) begin
            // max_pc_out × typical_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'hFFFF_FFFC, 32'h0, 32'h0040_0004);
            // max_pc_out × zero_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'hFFFF_FFFC, 32'h0, 32'h0000_0000);
            // max_pc_out × max_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'hFFFF_FFFC, 32'h0, 32'hFFFF_FFFF);
            // typical_pc_out × max_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'h0040_0010, 32'h0, 32'hFFFF_FFFF);
            // typical_pc_out × zero_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'h0040_0010, 32'h0, 32'h0000_0000);
            // zero_pc_out × typical_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'h0000_0000, 32'h0, 32'h0040_0004);
            // zero_pc_out × max_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'h0000_0000, 32'h0, 32'hFFFF_FFFF);
            // zero_pc_out × zero_pc_next
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b0,
                32'h0, 32'h0, 5'd0,
                32'h0000_0000, 32'h0, 32'h0000_0000);
        end
        `uvm_info("IDIE_SEQ","TC-906: cx_pc all bins done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc906_seq


// ============================================================
// TC-907 — Close CG-08 cx_dur_post: fix sampling + sustained
// Also fixes the sampling bug: sample at flush-end transition
// Needs sustained flush (6+ cycles) → normal
// ============================================================
class IdIeRegister_tc907_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc907_seq)
    function new(string name = "IdIeRegister_tc907_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        // single flush → normal
        // single flush → normal
repeat(20) begin
    send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
    send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
        32'h1234_5678, 32'h0, 5'd1, 32'h0040_0000, 32'h0, 32'h0040_0004);
end

// burst flush (3 cycles) → normal
repeat(20) begin
    repeat(3) send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
    send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
        32'hAAAA_BBBB, 32'h0, 5'd2, 32'h0040_0008, 32'h0, 32'h0040_000C);
end

// sustained flush (7 cycles) → normal
repeat(20) begin
    repeat(7) send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
    send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
        32'hCCCC_DDDD, 32'h0, 5'd3, 32'h0040_0010, 32'h0, 32'h0040_0014);
end
        `uvm_info("IDIE_SEQ","TC-907: cx_dur_post all bins done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc907_seq


// ============================================================
// TC-908 — Close CG-09 cx_transition:
//          was_flush→to_reset and was_reset→to_flush
// ============================================================
class IdIeRegister_tc908_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc908_seq)
    function new(string name = "IdIeRegister_tc908_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            // was_flush → to_reset: flush then immediately reset
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
            send_reset();
            // was_reset → to_flush: reset then immediately flush
            send_reset();
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
            // back to normal
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h1111_2222, 32'h0, 5'd1, 32'h0040_000C, 32'h0, 32'h0040_0010);
        end
        `uvm_info("IDIE_SEQ","TC-908: flush→reset and reset→flush done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc908_seq


// ============================================================
// TC-909 — Close CG-10 cx_imm_mode:
//          positive_max and negative_min in all modes
//          zero × flush
// ============================================================
class IdIeRegister_tc909_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc909_seq)
    function new(string name = "IdIeRegister_tc909_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            // positive_max × normal
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0, 32'h0, 5'd1, 32'h0040_0000, 32'h7FFF_FFFF, 32'h0040_0004);
            // positive_max × flush
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
            // positive_max × reset
            begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b0;
                    id_ie_flush == 1'b0;
                    imm_ex_id   == 32'h7FFF_FFFF;
                }) `uvm_fatal("IDIE_SEQ","TC-909 pos_max reset: failed")
                tx.op_mode = MODE_RESET;
                finish_item(tx);
            end
            // negative_min × normal
            send_normal(7'h13, 3'h0, 3'h0, 6'h00, 1'b0, 1'b0, 1'b0, 1'b1,
                32'h0, 32'h0, 5'd1, 32'h0040_0008, 32'h8000_0000, 32'h0040_000C);
            // negative_min × flush
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);
            // negative_min × reset
            begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b0;
                    id_ie_flush == 1'b0;
                    imm_ex_id   == 32'h8000_0000;
                }) `uvm_fatal("IDIE_SEQ","TC-909 neg_min reset: failed")
                tx.op_mode = MODE_RESET;
                finish_item(tx);
            end
            // zero × flush
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);

        end
        `uvm_info("IDIE_SEQ","TC-909: imm_ex extreme values done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc909_seq
// ============================================================
// TC-910 — Hit all rd_id values x reset mode
// ============================================================
class IdIeRegister_tc910_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc910_seq)
    function new(string name = "IdIeRegister_tc910_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(10) begin
            for (int r = 0; r < 32; r++) begin
                tx = IdIeRegister_seq_item::type_id::create("tx");
                start_item(tx);
                tx.rst_n_default_c.constraint_mode(0);
                tx.flush_off_c.constraint_mode(0);
                if (!tx.randomize() with {
                    rst_n_val   == 1'b0;
                    id_ie_flush == 1'b0;
                    rd_id       == r[4:0];
                }) `uvm_fatal("IDIE_SEQ","TC-910: randomize() failed")
                tx.op_mode = MODE_RESET;
                finish_item(tx);
            end
        end
        `uvm_info("IDIE_SEQ","TC-910: all rd_id x reset done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc910_seq


// ============================================================
// TC-911 — Hit imm_ex extreme values x flush and reset
// ============================================================
class IdIeRegister_tc911_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc911_seq)
    function new(string name = "IdIeRegister_tc911_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            // typical_neg x reset
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b0;
                imm_ex_id   inside {[32'h8000_0001 : 32'hFFFF_FFFF]};
            }) `uvm_fatal("IDIE_SEQ","TC-911 typical_neg reset: failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);

            // typical_pos x reset
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b0;
                imm_ex_id   inside {[32'h0000_0001 : 32'h7FFF_FFFE]};
            }) `uvm_fatal("IDIE_SEQ","TC-911 typical_pos reset: failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);

            // negative_min x flush
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);

            // negative_min x reset
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b0;
                imm_ex_id   == 32'h8000_0000;
            }) `uvm_fatal("IDIE_SEQ","TC-911 negative_min reset: failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);

            // positive_max x flush
            send_flush(7'h13, 32'h0, 32'h0, 5'd0, 1'b0, 1'b0);

            // positive_max x reset
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b0;
                imm_ex_id   == 32'h7FFF_FFFF;
            }) `uvm_fatal("IDIE_SEQ","TC-911 positive_max reset: failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);

            // zero x flush
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b1;
                id_ie_flush == 1'b1;
                imm_ex_id   == 32'h0000_0000;
            }) `uvm_fatal("IDIE_SEQ","TC-911 zero flush: failed")
            tx.op_mode = MODE_FLUSH;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ","TC-911: imm_ex x flush/reset done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc911_seq


// ============================================================
// TC-912 — reset_mode x all_zero data
// ============================================================
class IdIeRegister_tc912_seq extends IdIeRegister_base_seq;
    `uvm_object_utils(IdIeRegister_tc912_seq)
    function new(string name = "IdIeRegister_tc912_seq");
        super.new(name);
    endfunction
    task body();
        IdIeRegister_seq_item tx;
        repeat(20) begin
            tx = IdIeRegister_seq_item::type_id::create("tx");
            start_item(tx);
            tx.rst_n_default_c.constraint_mode(0);
            tx.flush_off_c.constraint_mode(0);
            if (!tx.randomize() with {
                rst_n_val   == 1'b0;
                id_ie_flush == 1'b0;
                rd_1_id     == 32'h0;
                rd_2_id     == 32'h0;
            }) `uvm_fatal("IDIE_SEQ","TC-912: randomize() failed")
            tx.op_mode = MODE_RESET;
            finish_item(tx);
        end
        `uvm_info("IDIE_SEQ","TC-912: reset x all_zero done",UVM_LOW)
    endtask
endclass : IdIeRegister_tc912_seq

`endif // IDIEREGSITER_SEQUENCES_SV
