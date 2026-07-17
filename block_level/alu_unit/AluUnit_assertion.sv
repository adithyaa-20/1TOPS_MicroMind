`ifndef ALUUNIT_ASSERTION_SV
`define ALUUNIT_ASSERTION_SV

// ─────────────────────────────────────────────────────────────────────────────
//  Bind this module into AluUnit in the testbench top:
//      bind AluUnit AluUnit_assertion #(.WIDTH(32)) u_assert(.clk(...), .*);
//  (The ALU is combinational so clk is only used for the $rose guards.)
// ─────────────────────────────────────────────────────────────────────────────
module AluUnit_assertion #(parameter WIDTH = 32) (
    input  logic             clk,
    input  logic [WIDTH-1:0] data_1,
    input  logic [WIDTH-1:0] data_2,
    input  logic [5:0]       alu_ctrl,
    input  logic [WIDTH-1:0] alu_result,
    input  logic             branch_taken,
    input  logic             misalign_load,
    input  logic             misalign_store
);

    // ─── ALU opcodes (must match header.vh) ──────────────────────────────────
    localparam ALU_ADD=1,  ALU_SUB=2,  ALU_BEQ=28, ALU_BNE=29;
    localparam ALU_BLT=30, ALU_BGE=31, ALU_BLTU=32, ALU_BGEU=33;
    localparam ALU_JALR=34;
    localparam ALU_LB=20, ALU_LH=21, ALU_LW=22, ALU_LBU=23, ALU_LHU=24;
    localparam ALU_SB=25, ALU_SH=26, ALU_SW=27;

    // ─── branch_taken must be 0 for non-branch opcodes ───────────────────────
    property p_no_spurious_branch;
        @(posedge clk)
        !(alu_ctrl inside {ALU_BEQ, ALU_BNE, ALU_BLT,
                           ALU_BGE, ALU_BLTU, ALU_BGEU})
        |-> (branch_taken == 1'b0);
    endproperty
    a_no_spurious_branch: assert property (p_no_spurious_branch)
        else `uvm_error("ASSERT",
            $sformatf("branch_taken asserted for non-branch ctrl=%0d", alu_ctrl))

    // ─── BEQ: taken iff equal ─────────────────────────────────────────────────
    property p_beq;
        @(posedge clk)
        (alu_ctrl == ALU_BEQ) |->
            (branch_taken == (data_1 == data_2));
    endproperty
    a_beq: assert property (p_beq)
        else `uvm_error("ASSERT", "BEQ branch_taken mismatch")

    // ─── BNE: taken iff not equal ─────────────────────────────────────────────
    property p_bne;
        @(posedge clk)
        (alu_ctrl == ALU_BNE) |->
            (branch_taken == (data_1 != data_2));
    endproperty
    a_bne: assert property (p_bne)
        else `uvm_error("ASSERT", "BNE branch_taken mismatch")

    // ─── ADD result ───────────────────────────────────────────────────────────
    property p_add;
        @(posedge clk)
        (alu_ctrl == ALU_ADD) |->
            (alu_result == (data_1 + data_2));
    endproperty
    a_add: assert property (p_add)
        else `uvm_error("ASSERT", "ADD result mismatch")

    // ─── SUB result ───────────────────────────────────────────────────────────
    property p_sub;
        @(posedge clk)
        (alu_ctrl == ALU_SUB) |->
            (alu_result == (data_1 - data_2));
    endproperty
    a_sub: assert property (p_sub)
        else `uvm_error("ASSERT", "SUB result mismatch")

    // ─── JALR: LSB of result must be 0 ───────────────────────────────────────
    property p_jalr_lsb;
        @(posedge clk)
        (alu_ctrl == ALU_JALR) |-> (alu_result[0] == 1'b0);
    endproperty
    a_jalr_lsb: assert property (p_jalr_lsb)
        else `uvm_error("ASSERT", "JALR result LSB is not 0")

    // ─── branch ops must NOT change alu_result ────────────────────────────────
    property p_branch_result_zero;
        @(posedge clk)
        (alu_ctrl inside {ALU_BEQ, ALU_BNE, ALU_BLT,
                          ALU_BGE, ALU_BLTU, ALU_BGEU})
        |-> (alu_result == {WIDTH{1'b0}});
    endproperty
    a_branch_result_zero: assert property (p_branch_result_zero)
        else `uvm_error("ASSERT", "Branch op produced non-zero alu_result")

    // ─── misalign_load correctness on load ops ───────────────────────────────
    property p_misalign_load;
        @(posedge clk)
        (alu_ctrl inside {ALU_LB, ALU_LH, ALU_LW, ALU_LBU, ALU_LHU}) |->
            (misalign_load == (alu_result[1:0] != 2'b00));
    endproperty
    a_misalign_load: assert property (p_misalign_load)
        else `uvm_error("ASSERT", "misalign_load mismatch on load op")

    // ─── misalign_store correctness on store ops ─────────────────────────────
    property p_misalign_store;
        @(posedge clk)
        (alu_ctrl inside {ALU_SB, ALU_SH, ALU_SW}) |->
            (misalign_store == (alu_result[1:0] != 2'b00));
    endproperty
    a_misalign_store: assert property (p_misalign_store)
        else `uvm_error("ASSERT", "misalign_store mismatch on store op")

    // ─── both flags must be 0 for non-load/store ops (catches latch bugs) ───
    property p_no_spurious_misalign;
        @(posedge clk)
        !(alu_ctrl inside {ALU_LB, ALU_LH, ALU_LW, ALU_LBU, ALU_LHU,
                           ALU_SB, ALU_SH, ALU_SW})
        |-> (misalign_load == 1'b0 && misalign_store == 1'b0);
    endproperty
    a_no_spurious_misalign: assert property (p_no_spurious_misalign)
        else `uvm_error("ASSERT", "misalign flag set for non-load/store op")

    // ─── load and store misalign should never both be set ───────────────────
    property p_misalign_mutex;
        @(posedge clk)
	disable iff ($isunknown(misalign_load) || $isunknown(misalign_store))
        !(misalign_load && misalign_store);
    endproperty
    a_misalign_mutex: assert property (p_misalign_mutex)
        else `uvm_error("ASSERT", $sformatf(
            "misalign_load and misalign_store both asserted | alu_ctrl=%0d data_1=0x%08h data_2=0x%08h misalign_load=%0b misalign_store=%0b",
            alu_ctrl, data_1, data_2, misalign_load, misalign_store))

endmodule

`endif // ALUUNIT_ASSERTION_SV
