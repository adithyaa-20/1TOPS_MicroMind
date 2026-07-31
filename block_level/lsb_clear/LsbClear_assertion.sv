`ifndef LSBCLEAR_ASSERTION_SV
`define LSBCLEAR_ASSERTION_SV

module LsbClear_assertion #(parameter WIDTH = 32, parameter ALU_OP_W = 6) (
    input logic                 clk,
    input logic [WIDTH-1:0]     alu_result,
    input logic [ALU_OP_W-1:0]  alu_op,
    input logic [WIDTH-1:0]     jalr_pc,
    input logic                 instruction_address_misalign
);

    // ─── 1. jalr_pc LSB must always be 0 ───────────────────────────────────────
    A_JALR_LSB_ZERO: assert property (
        @(posedge clk)
        jalr_pc[0] === 1'b0
    ) else $error("A_JALR_LSB_ZERO FAILED: jalr_pc=0x%0h", jalr_pc);

    // ─── 2. Upper bits preserved ────────────────────────────────────────────────
    A_JALR_UPPER_BITS: assert property (
        @(posedge clk)
        jalr_pc[WIDTH-1:1] === alu_result[WIDTH-1:1]
    ) else $error("A_JALR_UPPER_BITS FAILED: alu_result=0x%0h jalr_pc=0x%0h", alu_result, jalr_pc);

    // ─── 3. Misalign set only when JALR AND unaligned ───────────────────────────
    A_MISALIGN_SET: assert property (
        @(posedge clk)
        ((alu_op == `ALU_JALR) && (jalr_pc[1:0] != 2'b00)) |-> (instruction_address_misalign === 1'b1)
    ) else $error("A_MISALIGN_SET FAILED: alu_op=%0d alu_result=0x%0h", alu_op, alu_result);

    // ─── 4. Misalign clear when aligned OR not JALR ─────────────────────────────
    A_MISALIGN_CLEAR: assert property (
        @(posedge clk)
        ((alu_op != `ALU_JALR) || (jalr_pc[1:0] == 2'b00)) |-> (instruction_address_misalign === 1'b0)
    ) else $error("A_MISALIGN_CLEAR FAILED: alu_op=%0d alu_result=0x%0h", alu_op, alu_result);

    // ─── 5. All-zeros ───────────────────────────────────────────────────────────
    A_ALL_ZEROS: assert property (
        @(posedge clk)
        (alu_result === '0) |-> (jalr_pc === '0)
    ) else $error("A_ALL_ZEROS FAILED: jalr_pc=0x%0h", jalr_pc);

    // ─── 6. All-ones ────────────────────────────────────────────────────────────
    A_ALL_ONES: assert property (
        @(posedge clk)
        (alu_result === '1) |-> (jalr_pc === {{(WIDTH-1){1'b1}}, 1'b0})
    ) else $error("A_ALL_ONES FAILED: jalr_pc=0x%0h", jalr_pc);

    // ─── Cover properties ────────────────────────────────────────────────────────
    C_ALIGNED:     cover property (@(posedge clk) alu_result[1:0] == 2'b00);
    C_LSB1_SET:    cover property (@(posedge clk) alu_result[1:0] == 2'b01);
    C_BIT1_SET:    cover property (@(posedge clk) alu_result[1:0] == 2'b10);
    C_BOTH_SET:    cover property (@(posedge clk) alu_result[1:0] == 2'b11);
    C_ALL_ZEROS:   cover property (@(posedge clk) alu_result === '0);
    C_ALL_ONES:    cover property (@(posedge clk) alu_result === '1);
    C_JALR_LSB0:   cover property (@(posedge clk) jalr_pc[0] === 1'b0);
    C_IS_JALR:     cover property (@(posedge clk) alu_op == `ALU_JALR);
    C_NOT_JALR:    cover property (@(posedge clk) alu_op != `ALU_JALR);
    C_MISALIGN_HI: cover property (@(posedge clk) instruction_address_misalign === 1'b1);
    C_MISALIGN_LO: cover property (@(posedge clk) instruction_address_misalign === 1'b0);

endmodule

`endif
