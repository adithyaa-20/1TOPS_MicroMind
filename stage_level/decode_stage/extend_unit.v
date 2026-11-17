`include "header.vh"

module ExtendUnit #(
    parameter DATA_WIDTH = 32
) (
    input  wire [DATA_WIDTH-1:7] imm,
    input  wire [2:0]            imm_src,
    output reg  [DATA_WIDTH-1:0] imm_ex
);

    always @(*) begin : comb_extend_unit
        imm_ex = {DATA_WIDTH{1'b0}};

        case (imm_src)
            `IMM_ITYPE : imm_ex = {{20{imm[31]}}, imm[31:20]};
            `IMM_STYPE : imm_ex = {{20{imm[31]}}, imm[31:25], imm[11:7]};
            `IMM_BTYPE : imm_ex = {{19{imm[31]}}, imm[31], imm[7], imm[30:25], imm[11:8], 1'b0};
            `IMM_LUI   : imm_ex = {imm[31:12], 12'b0};
            `IMM_AUIPC : imm_ex = {imm[31:12], 12'b0};
            `IMM_JAL   : imm_ex = {{11{imm[31]}}, imm[31], imm[19:12], imm[20], imm[30:21], 1'b0};
            `IMM_JALR  : imm_ex = {{20{imm[31]}}, imm[31:20]};
            default    : imm_ex = {DATA_WIDTH{1'b0}};
        endcase
    end

endmodule

