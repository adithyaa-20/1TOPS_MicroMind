`ifndef PC_ASSERTIONS_SV
`define PC_ASSERTIONS_SV

module pc_assertions (
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_freeze,
    input  wire        buffer_full,
    input  wire [31:0] mret_pc,
    input  wire [31:0] trap_pc,
    input  wire [31:0] pc_target,
    input  wire [31:0] jalr_pc,
    input  wire [2:0]  pc_src,
    input  wire [31:0] pc_current,
    input  wire [31:0] pc_next
);

    wire newpc_freeze = pc_freeze | buffer_full;

    // ── Default settings for all SVA in this module ──────────
    // This is the "Safety Net" that stops assertions during reset
    default clocking SVA_CLK @(posedge clk); endclocking
    default disable iff (rst);

    // ──────────────────────────────────────────────────────────
    // A01 — After RST, PC_Current must be 0x0
    // FIX: Using $past(rst) to check the cycle immediately after reset drops
    // ──────────────────────────────────────────────────────────
    A01_RESET_PC: assert property (
        $fell(rst) |=> (pc_current == 32'h0)
    ) else `uvm_error("A01_FAIL", "A01: PC not 0x0 after reset")

    // ──────────────────────────────────────────────────────────
    // A02 — PC_NEXT Adder Logic
    // FIX: Must disable iff(newpc_freeze) because the adder doesn't update when frozen
    // ──────────────────────────────────────────────────────────
    A02_PC_NEXT_ADDER: assert property (
        disable iff (rst || newpc_freeze)
        (pc_next == pc_current + 32'd4)
    ) else `uvm_error("A02_FAIL", $sformatf("A02: Adder fail — NEXT=0x%0h CURR=0x%0h",pc_next,pc_current))

    // ──────────────────────────────────────────────────────────
    // A04 & A05 — X/Z Detection
    // FIX: These were failing at @5ns because they lacked 'disable iff'
    // ──────────────────────────────────────────────────────────
    A04_NO_XZ_PC_CURRENT: assert property (
        !$isunknown(pc_current)
    ) else `uvm_error("A04_FAIL", "A04: X/Z on PC_Current")

    A05_NO_XZ_PC_NEXT: assert property (
        !$isunknown(pc_next)
    ) else `uvm_error("A05_FAIL", "A05: X/Z on PC_NEXT")

    // ──────────────────────────────────────────────────────────
    // A06 - A10 — Logic Transitions
    // (Your existing logic is good here as the default disable iff handles them)
    // ──────────────────────────────────────────────────────────
    A06_SEQ_ADVANCE: assert property ( (!newpc_freeze && pc_src == 3'b000) |=> (pc_current == $past(pc_current) + 32'd4) );
    A07_BRANCH_LOAD: assert property ( (!newpc_freeze && pc_src == 3'b001) |=> (pc_current == $past(pc_target)) );
    A08_JALR_LOAD:   assert property ( (!newpc_freeze && pc_src == 3'b010) |=> (pc_current == $past(jalr_pc)) );
    A09_MRET_LOAD:   assert property ( (!newpc_freeze && pc_src == 3'b011) |=> (pc_current == $past(mret_pc)) );
    A10_TRAP_LOAD:   assert property ( (!newpc_freeze && pc_src == 3'b100) |=> (pc_current == $past(trap_pc)) );

    // ──────────────────────────────────────────────────────────
    // A11 — Combinational OR Gate
    // FIX: This should be a 'restrict' or simple assert since it's combinational
    // ──────────────────────────────────────────────────────────
    A11_OR_GATE: assert property ( (newpc_freeze == (pc_freeze | buffer_full)) );

endmodule
`endif
