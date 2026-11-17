`include "header.vh"

module LsbClear #(
    parameter WIDTH    = 32,
    parameter ALU_OP_W = 6
)(
    input  wire [WIDTH-1:0]    alu_result,
    input  wire [ALU_OP_W-1:0] alu_op,        // ALU operation select (from ID/IE)

    output wire [WIDTH-1:0]    jalr_pc,
    output wire                instruction_address_misalign
);

    // JALR target address
    assign jalr_pc = {alu_result[WIDTH-1:1], 1'b0};

    // Misalignment check only valid/active for JALR instructions
    assign instruction_address_misalign =
           (alu_op == `ALU_JALR) & (jalr_pc[1:0] != 2'b00);

endmodule

