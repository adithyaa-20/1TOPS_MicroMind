`ifndef INSTRUCTIONDECODER_IF_SV
`define INSTRUCTIONDECODER_IF_SV

interface InstructionDecoder_if;

    // Clock (used only to sample assertions; DUT itself is combinational)
    logic        clk;

    // Input
    logic [31:0] inst_out;

    // Outputs
    logic [6:0]  op_code;
    logic [2:0]  fn_3;
    logic [6:0]  fn_7;
    logic [4:0]  rs_1;
    logic [4:0]  rs_2;
    logic [4:0]  rd;
    logic [31:0] imm;
    logic [31:0] zimm;
    logic        csr_imm_sel;
    logic        illegal_inst;
    logic        ecall;
    logic        ebreak;
    logic        csr_enable;
    logic        mret;

endinterface : InstructionDecoder_if

`endif // INSTRUCTIONDECODER_IF_SV
