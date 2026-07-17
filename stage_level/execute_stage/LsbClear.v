`include "header.vh"

module LsbClear #(
    parameter WIDTH = 32
)(
    input  wire [WIDTH-1:0] alu_result,

    output wire [WIDTH-1:0] jalr_pc,
    output wire             instruction_address_misalign
);

    // JALR target address
    assign jalr_pc = {alu_result[WIDTH-1:1], 1'b0};

    // Check original ALU result alignment
    assign instruction_address_misalign =
           (alu_result[1:0] != 2'b00);

endmodule
