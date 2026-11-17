`include "header.vh"

module KoggeStoneAdder #(
    parameter WIDTH = 32
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire             cin,
    output wire [WIDTH-1:0] sum,
    output wire             cout
);

    localparam LEVELS = $clog2(WIDTH);

    wire [WIDTH-1:0] p0     = a ^ b;
    wire [WIDTH-1:0] g_init = (a & b) | ({{(WIDTH-1){1'b0}}, cin} & p0);

    wire [WIDTH-1:0] G [0:LEVELS];
    wire [WIDTH-1:0] P [0:LEVELS];

    assign G[0] = g_init;
    assign P[0] = p0;

    genvar l, i;
    generate
        for (l = 0; l < LEVELS; l = l + 1) begin : lvl
            for (i = 0; i < WIDTH; i = i + 1) begin : bit_i
                if (i >= (1 << l)) begin : combine
                    assign G[l+1][i] = G[l][i] | (P[l][i] & G[l][i-(1<<l)]);
                    assign P[l+1][i] = P[l][i] & P[l][i-(1<<l)];
                end else begin : pass
                    assign G[l+1][i] = G[l][i];
                    assign P[l+1][i] = P[l][i];
                end
            end
        end
    endgenerate

    assign sum  = p0 ^ {G[LEVELS][WIDTH-2:0], cin};
    assign cout = G[LEVELS][WIDTH-1];

endmodule


module AluUnit #(
    parameter WIDTH      = 32,
    parameter CTRL_WIDTH = 6
)(
    input  wire [WIDTH-1:0]      data_1,
    input  wire [WIDTH-1:0]      data_2,
    input  wire [CTRL_WIDTH-1:0] alu_ctrl,

    output reg  [WIDTH-1:0]      alu_result,
    output reg                   branch_taken
);

    wire is_sub = (alu_ctrl == `ALU_SUB);

    wire [WIDTH-1:0] addsub;
    wire             addsub_cout;

    KoggeStoneAdder #(.WIDTH(WIDTH)) u_adder (
        .a   (data_1),
        .b   (data_2 ^ {WIDTH{is_sub}}),
        .cin (is_sub),
        .sum (addsub),
        .cout(addsub_cout)
    );

    wire lt_u = (data_1 < data_2);
    wire lt_s = ({~data_1[WIDTH-1], data_1[WIDTH-2:0]} <
                 {~data_2[WIDTH-1], data_2[WIDTH-2:0]});
    wire eq   = (data_1 == data_2);

    wire [WIDTH-1:0] slt_u_result = {{(WIDTH-1){1'b0}}, lt_u};
    wire [WIDTH-1:0] slt_s_result = {{(WIDTH-1){1'b0}}, lt_s};

    wire [$clog2(WIDTH)-1:0] shamt = data_2[$clog2(WIDTH)-1:0];

    always @(*) begin
        alu_result   = {WIDTH{1'b0}};
        branch_taken = 1'b0;

        case (alu_ctrl)

            `ALU_ADD,
            `ALU_SUB,
            `ALU_ADDI,
            `ALU_JALR,
            `ALU_LB,
            `ALU_LH,
            `ALU_LW,
            `ALU_LBU,
            `ALU_LHU,
            `ALU_SB,
            `ALU_SH,
            `ALU_SW:   alu_result = addsub;

            `ALU_XOR,
            `ALU_XORI: alu_result = data_1 ^ data_2;

            `ALU_OR,
            `ALU_ORI:  alu_result = data_1 | data_2;

            `ALU_AND,
            `ALU_ANDI: alu_result = data_1 & data_2;

            `ALU_SLL,
            `ALU_SLLI: alu_result = data_1 << shamt;

            `ALU_SRL,
            `ALU_SRLI: alu_result = data_1 >> shamt;

            `ALU_SRA,
            `ALU_SRAI: alu_result = $signed(data_1) >>> shamt;

            `ALU_SLT,
            `ALU_SLTI:  alu_result = slt_s_result;

            `ALU_SLTU,
            `ALU_SLTIU: alu_result = slt_u_result;

            `ALU_BEQ:  branch_taken = eq;
            `ALU_BNE:  branch_taken = ~eq;
            `ALU_BLT:  branch_taken = lt_s;
            `ALU_BGE:  branch_taken = ~lt_s;
            `ALU_BLTU: branch_taken = lt_u;
            `ALU_BGEU: branch_taken = ~lt_u;

            `ALU_MUL,
            `ALU_DIV,
            `ALU_REM,
            `ALU_REMU,
            `ALU_MULH,
            `ALU_DIVU,
            `ALU_MULSU,
            `ALU_MULU: alu_result = {WIDTH{1'b0}};

            default: begin
                alu_result   = {WIDTH{1'b0}};
                branch_taken = 1'b0;
            end

        endcase
    end

endmodule
