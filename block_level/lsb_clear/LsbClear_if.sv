`ifndef LSBCLEAR_IF_SV
`define LSBCLEAR_IF_SV

interface LsbClear_if #(parameter WIDTH = 32, parameter ALU_OP_W = 6) (input logic clk);
    logic [WIDTH-1:0]    alu_result;
    logic [ALU_OP_W-1:0] alu_op;
    logic [WIDTH-1:0]    jalr_pc;
    logic                instruction_address_misalign;
endinterface

`endif
