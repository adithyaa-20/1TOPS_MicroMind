`include "header.vh"

module AluUnit #(
    parameter WIDTH = 32
)(
    input  wire [WIDTH-1:0] data_1,
    input  wire [WIDTH-1:0] data_2,
    input  wire [5:0]       alu_ctrl,

    output reg  [WIDTH-1:0] alu_result,
    output reg              branch_taken,
    output reg              misalign_load,
    output reg              misalign_store
);

always @(*) begin
    // Default assignments
    alu_result   = {WIDTH{1'b0}};
    branch_taken = 1'b0;
    misalign_load = 1'b0;
    misalign_store = 1'b0;

    case (alu_ctrl)

        // =====================================
        // R-TYPE
        // =====================================
        `ALU_ADD:  alu_result = data_1 + data_2;
        `ALU_SUB:  alu_result = data_1 - data_2;
        `ALU_XOR:  alu_result = data_1 ^ data_2;
        `ALU_OR:   alu_result = data_1 | data_2;
        `ALU_AND:  alu_result = data_1 & data_2;

        `ALU_SLL:  alu_result = data_1 << data_2[$clog2(WIDTH)-1:0];
        `ALU_SRL:  alu_result = data_1 >> data_2[$clog2(WIDTH)-1:0];
        `ALU_SRA:  alu_result = $signed(data_1) >>> data_2[$clog2(WIDTH)-1:0];

        `ALU_SLT:  alu_result = ($signed(data_1) < $signed(data_2)) ?
                                {{(WIDTH-1){1'b0}},1'b1} :
                                {WIDTH{1'b0}};

        `ALU_SLTU: alu_result = (data_1 < data_2) ?
                                {{(WIDTH-1){1'b0}},1'b1} :
                                {WIDTH{1'b0}};

        // =====================================
        // I-TYPE
        // =====================================
        `ALU_ADDI:  alu_result = data_1 + data_2;
        `ALU_XORI:  alu_result = data_1 ^ data_2;
        `ALU_ORI:   alu_result = data_1 | data_2;
        `ALU_ANDI:  alu_result = data_1 & data_2;

        `ALU_SLLI:  alu_result = data_1 << data_2[$clog2(WIDTH)-1:0];
        `ALU_SRLI:  alu_result = data_1 >> data_2[$clog2(WIDTH)-1:0];
        `ALU_SRAI:  alu_result = $signed(data_1) >>> data_2[$clog2(WIDTH)-1:0];

        `ALU_SLTI:  alu_result = ($signed(data_1) < $signed(data_2)) ?
                                 {{(WIDTH-1){1'b0}},1'b1} :
                                 {WIDTH{1'b0}};

        `ALU_SLTIU: alu_result = (data_1 < data_2) ?
                                 {{(WIDTH-1){1'b0}},1'b1} :
                                 {WIDTH{1'b0}};

        // =====================================
        // LOAD
        //=====================================
        `ALU_LB,
        `ALU_LH,
        `ALU_LW,
        `ALU_LBU,
        `ALU_LHU: begin
        // Calculate effective memory address
        alu_result = data_1 + data_2;

        // Common alignment check
        if (alu_result[1:0] != 2'b00)
           misalign_load = 1'b1;
        end

       //=====================================
       // STORE
       //=====================================
      `ALU_SB,
      `ALU_SH,
      `ALU_SW: begin
      // Calculate effective memory address
      alu_result = data_1 + data_2;

      // Common alignment check
       if (alu_result[1:0] != 2'b00)
          misalign_store = 1'b1;
       end

        // =====================================
        // BRANCH
        // =====================================
        `ALU_BEQ:  branch_taken = (data_1 == data_2);
        `ALU_BNE:  branch_taken = (data_1 != data_2);
        `ALU_BLT:  branch_taken = ($signed(data_1) < $signed(data_2));
        `ALU_BGE:  branch_taken = ($signed(data_1) >= $signed(data_2));
        `ALU_BLTU: branch_taken = (data_1 < data_2);
        `ALU_BGEU: branch_taken = (data_1 >= data_2);

        // =====================================
        // JALR
        // =====================================
        `ALU_JALR: begin
            alu_result = (data_1 + data_2) &
                         {{(WIDTH-1){1'b1}},1'b0};
        end

        // =====================================
        // M EXTENSION
        // =====================================
        `ALU_MUL,
        `ALU_DIV,
        `ALU_REM,
        `ALU_REMU,
        `ALU_MULH,
        `ALU_DIVU,
        `ALU_MULSU,
        `ALU_MULU: begin
            alu_result = {WIDTH{1'b0}};
        end

        default: begin
            alu_result   = {WIDTH{1'b0}};
            branch_taken = 1'b0;
            misalign_load = 1'b0;
            misalign_store = 1'b0;
        end

    endcase
end

endmodule
