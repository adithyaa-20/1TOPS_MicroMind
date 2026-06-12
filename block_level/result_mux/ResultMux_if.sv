`ifndef RESULTMUX_IF_SV
`define RESULTMUX_IF_SV

interface ResultMux_if (input logic clk);
    logic [31:0] alu_result;
    logic [31:0] rd_mem;
    logic [31:0] pc_next;
    logic [31:0] pc_target;
    logic [31:0] imm_ex;
    logic [31:0] md_result;
    logic [31:0] csr_rdata;
    logic [2:0]  result_src_ie;
    logic [31:0] result;
endinterface

`endif
