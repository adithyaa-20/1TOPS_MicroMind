import uvm_pkg::*;
`include "uvm_macros.svh"

`include "IdIeRegister_if.sv"
`include "IdIeRegister_assertions.sv"
`include "IdIeRegister_seq_item.sv"
`include "IdIeRegister_sequencer.sv"
`include "IdIeRegister_driver.sv"
`include "IdIeRegister_monitor.sv"
`include "IdIeRegister_agent.sv"
`include "IdIeRegister_scoreboard.sv"
`include "IdIeRegister_coverage.sv"
`include "IdIeRegister_env.sv"
`include "IdIeRegister_sequences.sv"
`include "IdIeRegister_test.sv"

module IdIeRegister_tb_top;

    parameter OP_CODE_W    = 7;
    parameter FN_3_W       = 3;
    parameter RESULT_SRC_W = 3;
    parameter ALU_CTRL_W   = 6;
    parameter DATA_W       = 32;
    parameter RD_W         = 5;

    bit clk;
    bit rst_n;

    //==========================
    // Clock generation: 10ns period
    //==========================
    always #5 clk = ~clk;

    //==========================
    // Reset generation
    //==========================
    initial begin
        clk   = 0;
        rst_n = 0;
        repeat (5) @(posedge clk);
        rst_n = 1;
    end

    //==========================
    // Interface instance
    //==========================
    IdIeRegister_if #(
        .OP_CODE_W(OP_CODE_W), .FN_3_W(FN_3_W), .RESULT_SRC_W(RESULT_SRC_W),
        .ALU_CTRL_W(ALU_CTRL_W), .DATA_W(DATA_W), .RD_W(RD_W)
    ) tb_if (
        .clk(clk),
        .rst_n(rst_n)
    );

    //==========================
    // DUT instance
    //==========================
    IdIeRegister #(
        .OP_CODE_W(OP_CODE_W), .FN_3_W(FN_3_W), .RESULT_SRC_W(RESULT_SRC_W),
        .ALU_CTRL_W(ALU_CTRL_W), .DATA_W(DATA_W), .RD_W(RD_W)
    ) dut (
        .op_code_id(tb_if.op_code_id),
        .fn_3_id(tb_if.fn_3_id),
        .result_src_id(tb_if.result_src_id),
        .mem_wr_id(tb_if.mem_wr_id),
        .mem_r_id(tb_if.mem_r_id),
        .alu_ctrl_id(tb_if.alu_ctrl_id),
        .alu_src_id(tb_if.alu_src_id),
        .reg_wr_id(tb_if.reg_wr_id),
        .rd_1_id(tb_if.rd_1_id),
        .rd_2_id(tb_if.rd_2_id),
        .rd_id(tb_if.rd_id),
        .pc_out_id(tb_if.pc_out_id),
        .imm_ex_id(tb_if.imm_ex_id),
        .pc_next_id(tb_if.pc_next_id),
        .fw_1_id(tb_if.fw_1_id),   // <-- new
        .fw_2_id(tb_if.fw_2_id),   // <-- new

        .clk(clk),
        .rst_n(rst_n),
        .id_ie_flush(tb_if.id_ie_flush),
        .id_ie_stall(tb_if.id_ie_stall),

        .op_code_ie(tb_if.op_code_ie),
        .fn_3_ie(tb_if.fn_3_ie),
        .result_src_ie(tb_if.result_src_ie),
        .mem_wr_ie(tb_if.mem_wr_ie),
        .mem_r_ie(tb_if.mem_r_ie),
        .alu_ctrl_ie(tb_if.alu_ctrl_ie),
        .alu_src_ie(tb_if.alu_src_ie),
        .reg_wr_ie(tb_if.reg_wr_ie),
        .rd_1_ie(tb_if.rd_1_ie),
        .rd_2_ie(tb_if.rd_2_ie),
        .rd_ie(tb_if.rd_ie),
        .pc_out_ie(tb_if.pc_out_ie),
        .imm_ex_ie(tb_if.imm_ex_ie),
        .pc_next_ie(tb_if.pc_next_ie),
        .fw_1_ie(tb_if.fw_1_ie),   // <-- new
        .fw_2_ie(tb_if.fw_2_ie),   // <-- new
        .reg_wr_commit(tb_if.reg_wr_commit)
    );

    //==========================
    // SVA checker bind
    //==========================
    IdIeRegister_assertions #(
        .OP_CODE_W(OP_CODE_W), .FN_3_W(FN_3_W), .RESULT_SRC_W(RESULT_SRC_W),
        .ALU_CTRL_W(ALU_CTRL_W), .DATA_W(DATA_W), .RD_W(RD_W)
    ) u_assertions (
        .clk(clk),
        .rst_n(rst_n),
        .id_ie_flush(tb_if.id_ie_flush),
        .id_ie_stall(tb_if.id_ie_stall),
        .op_code_id(tb_if.op_code_id),
        .rd_1_id(tb_if.rd_1_id),
        .rd_id(tb_if.rd_id),
        .fw_1_id(tb_if.fw_1_id),   // <-- new
        .fw_2_id(tb_if.fw_2_id),   // <-- new
        .op_code_ie(tb_if.op_code_ie),
        .fn_3_ie(tb_if.fn_3_ie),
        .result_src_ie(tb_if.result_src_ie),
        .mem_wr_ie(tb_if.mem_wr_ie),
        .mem_r_ie(tb_if.mem_r_ie),
        .alu_ctrl_ie(tb_if.alu_ctrl_ie),
        .alu_src_ie(tb_if.alu_src_ie),
        .reg_wr_ie(tb_if.reg_wr_ie),
        .rd_1_ie(tb_if.rd_1_ie),
        .rd_2_ie(tb_if.rd_2_ie),
        .rd_ie(tb_if.rd_ie),
        .pc_out_ie(tb_if.pc_out_ie),
        .imm_ex_ie(tb_if.imm_ex_ie),
        .pc_next_ie(tb_if.pc_next_ie),
        .fw_1_ie(tb_if.fw_1_ie),   // <-- new
        .fw_2_ie(tb_if.fw_2_ie),   // <-- new
        .reg_wr_commit(tb_if.reg_wr_commit)
    );

    //==========================
    // UVM config_db virtual interface handoff
    //==========================
    initial begin
        uvm_config_db#(virtual IdIeRegister_if.DRIVER)::set(null, "*", "vif", tb_if);
        uvm_config_db#(virtual IdIeRegister_if.MONITOR)::set(null, "*", "vif", tb_if);
    end

    //==========================
    // Waveform dump (enabled via +dump plusarg to keep default runs light)
    //==========================
    initial begin
        if ($test$plusargs("DUMP_FSDB") || $test$plusargs("DUMP_VCD")) begin
            $dumpfile("IdIeRegister_tb.vcd");
            $dumpvars(0, IdIeRegister_tb_top);
        end
    end

    initial begin
        run_test();
    end

endmodule
