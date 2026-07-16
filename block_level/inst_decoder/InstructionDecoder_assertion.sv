`ifndef INSTRUCTIONDECODER_ASSERTION_SV
`define INSTRUCTIONDECODER_ASSERTION_SV

`include "header.vh"
`include "uvm_macros.svh"

module InstructionDecoder_assertion #(
    parameter INST_WIDTH   = 32,
    parameter OPCODE_WIDTH = 7,
    parameter FUNCT3_WIDTH = 3,
    parameter FUNCT7_WIDTH = 7,
    parameter REG_ADDR_W   = 5,
    parameter IMM_WIDTH    = 32,
    parameter CSR_ADDR_W   = 12
)(
    input logic clk,
    input logic [INST_WIDTH-1:0]   inst_out,
    input logic [OPCODE_WIDTH-1:0] op_code,
    input logic [FUNCT3_WIDTH-1:0] fn_3,
    input logic [FUNCT7_WIDTH-1:0] fn_7,
    input logic [REG_ADDR_W-1:0]   rs_1,
    input logic [REG_ADDR_W-1:0]   rs_2,
    input logic [REG_ADDR_W-1:0]   rd,
    input logic [IMM_WIDTH-1:7]    imm,
    input logic [REG_ADDR_W-1:0]   zimm,
    input logic csr_imm_sel,
    input logic illegal_inst,
    input logic ecall,
    input logic ebreak,
    input logic csr_enable,
    input logic mret
);

    import uvm_pkg::*;

    // Opcode field must always be reflected combinationally for any
    // instruction recognized as legal.
    property p_rtype_fields;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_RTYPE) |->
            (op_code == inst_out[6:0]) &&
            (fn_3    == inst_out[14:12]) &&
            (fn_7    == inst_out[31:25]) &&
            (rs_1    == inst_out[19:15]) &&
            (rs_2    == inst_out[24:20]) &&
            (rd      == inst_out[11:7]);
    endproperty
    a_rtype_fields: assert property (p_rtype_fields)
        else `uvm_error("ASSERT_ERR", "R-type field mismatch")

    property p_illegal_opcode;
        @(posedge clk)
        !(inst_out[6:0] inside {
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_LUI,   `OPCODE_AUIPC,
            `OPCODE_JAL,   `OPCODE_SYSTEM
        }) |-> illegal_inst;
    endproperty
    a_illegal_opcode: assert property (p_illegal_opcode)
        else `uvm_error("ASSERT_ERR", "Unrecognized opcode did not assert illegal_inst")

    property p_jalr_illegal_fn3;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_JALR && inst_out[14:12] != `FUNCT3_0) |-> illegal_inst;
    endproperty
    a_jalr_illegal_fn3: assert property (p_jalr_illegal_fn3)
        else `uvm_error("ASSERT_ERR", "JALR with fn3!=0 did not assert illegal_inst")

    property p_ecall_onehot;
        @(posedge clk)
        ecall |-> (!ebreak && !mret);
    endproperty
    a_ecall_onehot: assert property (p_ecall_onehot)
        else `uvm_error("ASSERT_ERR", "ecall not mutually exclusive with ebreak/mret")

    property p_ebreak_onehot;
        @(posedge clk)
        ebreak |-> (!ecall && !mret);
    endproperty
    a_ebreak_onehot: assert property (p_ebreak_onehot)
        else `uvm_error("ASSERT_ERR", "ebreak not mutually exclusive with ecall/mret")

    property p_mret_onehot;
        @(posedge clk)
        mret |-> (!ecall && !ebreak);
    endproperty
    a_mret_onehot: assert property (p_mret_onehot)
        else `uvm_error("ASSERT_ERR", "mret not mutually exclusive with ecall/ebreak")

    property p_csr_reg_variant;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM && fn_3 inside {`FUNCT3_1, `FUNCT3_2, `FUNCT3_3}) |->
            csr_enable && !csr_imm_sel;
    endproperty
    a_csr_reg_variant: assert property (p_csr_reg_variant)
        else `uvm_error("ASSERT_ERR", "CSRRW/S/C did not set csr_enable/csr_imm_sel correctly")

    property p_csr_imm_variant;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM && fn_3 inside {`FUNCT3_5, `FUNCT3_6, `FUNCT3_7}) |->
            csr_enable && csr_imm_sel;
    endproperty
    a_csr_imm_variant: assert property (p_csr_imm_variant)
        else `uvm_error("ASSERT_ERR", "CSRRWI/SI/CI did not set csr_enable/csr_imm_sel correctly")

    property p_illegal_no_side_effects;
        @(posedge clk)
        illegal_inst |-> (!ecall && !ebreak && !mret && !csr_enable);
    endproperty
    a_illegal_no_side_effects: assert property (p_illegal_no_side_effects)
        else `uvm_error("ASSERT_ERR", "illegal_inst asserted alongside a side-effect signal")

endmodule

`endif
