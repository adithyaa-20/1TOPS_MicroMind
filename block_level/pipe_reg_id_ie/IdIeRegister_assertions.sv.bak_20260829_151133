`ifndef IDIEREGISTER_ASSERTIONS_SV
`define IDIEREGISTER_ASSERTIONS_SV

// Note: uvm_pkg is already wildcard-imported by IdIeRegister_tb_top.sv
// before this file is `included, and uvm_macros.svh is include-guarded,
// so we don't repeat either here.

module IdIeRegister_assertions #(
    parameter OP_CODE_W    = 7,
    parameter FN_3_W       = 3,
    parameter RESULT_SRC_W = 3,
    parameter ALU_CTRL_W   = 6,
    parameter DATA_W       = 32,
    parameter RD_W         = 5
)(
    input wire clk,
    input wire rst_n,
    input wire id_ie_flush,
    input wire id_ie_stall,

    input wire [OP_CODE_W-1:0]    op_code_id,
    input wire [DATA_W-1:0]       rd_1_id,
    input wire [RD_W-1:0]         rd_id,
    input wire                    fw_1_id,   // <-- new
    input wire                    fw_2_id,   // <-- new

    input wire [OP_CODE_W-1:0]    op_code_ie,
    input wire [FN_3_W-1:0]       fn_3_ie,
    input wire [RESULT_SRC_W-1:0] result_src_ie,
    input wire                    mem_wr_ie,
    input wire                    mem_r_ie,
    input wire [ALU_CTRL_W-1:0]   alu_ctrl_ie,
    input wire                    alu_src_ie,
    input wire                    reg_wr_ie,
    input wire [DATA_W-1:0]       rd_1_ie,
    input wire [DATA_W-1:0]       rd_2_ie,
    input wire [RD_W-1:0]         rd_ie,
    input wire [DATA_W-1:0]       pc_out_ie,
    input wire [DATA_W-1:0]       imm_ex_ie,
    input wire [DATA_W-1:0]       pc_next_ie,
    input wire                    fw_1_ie,   // <-- new
    input wire                    fw_2_ie,   // <-- new
    input wire                    reg_wr_commit   // <-- new
);

    // Reset asynchronously (negedge rst_n) clears every output; sample one
    // cycle after reset deasserts so we're clear of the async transition.
    property p_reset_clears;
        @(posedge clk)
        $fell(rst_n) |=> (op_code_ie == '0 && fn_3_ie == '0 && result_src_ie == '0 &&
                           mem_wr_ie == 1'b0 && mem_r_ie == 1'b0 && alu_ctrl_ie == '0 &&
                           alu_src_ie == 1'b0 && reg_wr_ie == 1'b0 && rd_1_ie == '0 &&
                           rd_2_ie == '0 && rd_ie == '0 && pc_out_ie == '0 &&
                           imm_ex_ie == '0 && pc_next_ie == '0 &&
                           fw_1_ie == 1'b0 && fw_2_ie == 1'b0);
    endproperty
    a_reset_clears: assert property (p_reset_clears)
        else `uvm_error("ASSERT_FAIL", "Outputs not cleared following reset assertion")

    // Flush inserts a bubble on the next cycle, regardless of stall (flush
    // has priority over stall in the DUT's if/else chain).
    property p_flush_inserts_bubble;
        @(posedge clk) disable iff (!rst_n)
        id_ie_flush |=> (op_code_ie == '0 && fn_3_ie == '0 && result_src_ie == '0 &&
                          mem_wr_ie == 1'b0 && mem_r_ie == 1'b0 && alu_ctrl_ie == '0 &&
                          alu_src_ie == 1'b0 && reg_wr_ie == 1'b0 && rd_1_ie == '0 &&
                          rd_2_ie == '0 && rd_ie == '0 && pc_out_ie == '0 &&
                          imm_ex_ie == '0 && pc_next_ie == '0 &&
                          fw_1_ie == 1'b0 && fw_2_ie == 1'b0);
    endproperty
    a_flush_inserts_bubble: assert property (p_flush_inserts_bubble)
        else `uvm_error("ASSERT_FAIL", "Flush did not insert a bubble on the following cycle")

    // Stall (without flush) holds every EX-stage output steady.
    property p_stall_holds;
        @(posedge clk) disable iff (!rst_n)
        (id_ie_stall && !id_ie_flush) |=> (op_code_ie    == $past(op_code_ie)    &&
                                            fn_3_ie       == $past(fn_3_ie)       &&
                                            result_src_ie == $past(result_src_ie) &&
                                            mem_wr_ie     == $past(mem_wr_ie)     &&
                                            mem_r_ie      == $past(mem_r_ie)      &&
                                            alu_ctrl_ie   == $past(alu_ctrl_ie)   &&
                                            alu_src_ie    == $past(alu_src_ie)    &&
                                            reg_wr_ie     == $past(reg_wr_ie)     &&
                                            rd_1_ie       == $past(rd_1_ie)       &&
                                            rd_2_ie       == $past(rd_2_ie)       &&
                                            rd_ie         == $past(rd_ie)         &&
                                            pc_out_ie     == $past(pc_out_ie)     &&
                                            imm_ex_ie     == $past(imm_ex_ie)     &&
                                            pc_next_ie    == $past(pc_next_ie)    &&
                                            fw_1_ie       == $past(fw_1_ie)       &&
                                            fw_2_ie       == $past(fw_2_ie));
    endproperty
    a_stall_holds: assert property (p_stall_holds)
        else `uvm_error("ASSERT_FAIL", "Stall did not hold EX-stage outputs steady")

    // Normal pass-through: op_code/rd propagate unmodified when neither
    // flush nor stall is asserted. Chosen as light-weight always-on
    // representatives rather than duplicating the full scoreboard here.
    property p_passthrough_op_code;
        @(posedge clk) disable iff (!rst_n)
        (!id_ie_flush && !id_ie_stall) |=> (op_code_ie == $past(op_code_id));
    endproperty
    a_passthrough_op_code: assert property (p_passthrough_op_code)
        else `uvm_error("ASSERT_FAIL", "op_code_id did not pass through to op_code_ie")

    property p_passthrough_rd;
        @(posedge clk) disable iff (!rst_n)
        (!id_ie_flush && !id_ie_stall) |=> (rd_ie == $past(rd_id));
    endproperty
    a_passthrough_rd: assert property (p_passthrough_rd)
        else `uvm_error("ASSERT_FAIL", "rd_id did not pass through to rd_ie")

    property p_passthrough_fw1;
        @(posedge clk) disable iff (!rst_n)
        (!id_ie_flush && !id_ie_stall) |=> (fw_1_ie == $past(fw_1_id));
    endproperty
    a_passthrough_fw1: assert property (p_passthrough_fw1)
        else `uvm_error("ASSERT_FAIL", "fw_1_id did not pass through to fw_1_ie")

    property p_passthrough_fw2;
        @(posedge clk) disable iff (!rst_n)
        (!id_ie_flush && !id_ie_stall) |=> (fw_2_ie == $past(fw_2_id));
    endproperty
    a_passthrough_fw2: assert property (p_passthrough_fw2)
        else `uvm_error("ASSERT_FAIL", "fw_2_id did not pass through to fw_2_ie")

    // reg_wr_commit is purely combinational off reg_wr_ie & ~id_ie_stall,
    // so this is a same-cycle check (no |=>), unlike the registered
    // properties above.
    property p_reg_wr_commit_formula;
        @(posedge clk) disable iff (!rst_n)
        reg_wr_commit == (reg_wr_ie & ~id_ie_stall);
    endproperty
    a_reg_wr_commit_formula: assert property (p_reg_wr_commit_formula)
        else `uvm_error("ASSERT_FAIL", "reg_wr_commit != reg_wr_ie & ~id_ie_stall")

    // No X on outputs once out of reset.
    property p_no_x_outputs;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown({op_code_ie, fn_3_ie, result_src_ie, mem_wr_ie, mem_r_ie,
                     alu_ctrl_ie, alu_src_ie, reg_wr_ie, rd_1_ie, rd_2_ie,
                     rd_ie, pc_out_ie, imm_ex_ie, pc_next_ie,
                     fw_1_ie, fw_2_ie, reg_wr_commit});
    endproperty
    a_no_x_outputs: assert property (p_no_x_outputs)
        else `uvm_error("ASSERT_FAIL", "X/Z detected on EX-stage outputs while out of reset")

endmodule

`endif
