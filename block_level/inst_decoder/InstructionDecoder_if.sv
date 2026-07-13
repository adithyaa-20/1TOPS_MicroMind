`ifndef INSTRUCTIONDECODER_IF_SV
`define INSTRUCTIONDECODER_IF_SV

interface InstructionDecoder_if #(
    parameter INST_WIDTH   = 32,
    parameter OPCODE_WIDTH = 7,
    parameter FUNCT3_WIDTH = 3,
    parameter FUNCT7_WIDTH = 7,
    parameter REG_ADDR_W   = 5,
    parameter IMM_WIDTH    = 32,
    parameter CSR_ADDR_W   = 12
)(
    input wire clk
);

    // DUT is purely combinational; clk here is free-running and used
    // only to time driver stimulus application / assertion & monitor
    // sampling (same convention used for InstructionDecoder previously
    // and for ResultMux / PcSrcCtrlUnit).

    logic [INST_WIDTH-1:0]   inst_out;

    logic [OPCODE_WIDTH-1:0] op_code;
    logic [FUNCT3_WIDTH-1:0] fn_3;
    logic [FUNCT7_WIDTH-1:0] fn_7;

    logic [REG_ADDR_W-1:0]   rs_1;
    logic [REG_ADDR_W-1:0]   rs_2;
    logic [REG_ADDR_W-1:0]   rd;

    logic [IMM_WIDTH-1:0]    imm;
    logic [REG_ADDR_W-1:0]   zimm;

    logic csr_imm_sel;
    logic illegal_inst;
    logic ecall;
    logic ebreak;
    logic csr_enable;
    logic mret;

endinterface

`endif
