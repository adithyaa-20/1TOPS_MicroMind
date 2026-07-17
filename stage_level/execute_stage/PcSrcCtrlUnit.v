`include "header.vh"

module PcSrcCtrlUnit #(
       parameter OPCODE_WIDTH = 7,
       parameter PC_SRC_WIDTH = 3
) (
    input  wire [OPCODE_WIDTH-1:0] op_code_ie,
    input  wire       branch_taken,
    input  wire       trap_taken,
    input  wire       inst_decoder_mret,

    output reg [PC_SRC_WIDTH-1:0]  pc_src
);

always @(*) begin

    pc_src = `PC_NEXT_IN;

    // Highest priority
    if (trap_taken)
        pc_src = `TRAP_PC;

    else if (inst_decoder_mret)
        pc_src = `MRET_PC;

    else begin
        case (op_code_ie)

            // BEQ/BNE/BLT/BGE/BLTU/BGEU
            `OPCODE_BTYPE:
                if (branch_taken)
                    pc_src = `PC_TARGET;

            // JAL
            `OPCODE_JAL:
                pc_src = `PC_TARGET;

            // JALR
            `OPCODE_JALR:
                pc_src = `JALR_PC;

            default:
                pc_src = `PC_NEXT_IN;

        endcase
    end

end

endmodule
