`include "header.vh"

module LsbClear_tb_top;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // UVM files
    `include "LsbClear_seq_item.sv"
    `include "LsbClear_coverage.sv"
    `include "LsbClear_driver.sv"
    `include "LsbClear_monitor.sv"
    `include "LsbClear_scoreboard.sv"
    `include "LsbClear_seq.sv"
    `include "LsbClear_sequencer.sv"
    `include "LsbClear_agent.sv"
    `include "LsbClear_env.sv"
    `include "LsbClear_test.sv"

    parameter WIDTH = 32;

    // Clock
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    // Interface
    LsbClear_if #(WIDTH) if0 (.clk(clk));

    // DUT
    LsbClear #(.WIDTH(WIDTH)) dut (
        .alu_result                   (if0.alu_result),
        .alu_op                       (if0.alu_op),
        .jalr_pc                      (if0.jalr_pc),
        .instruction_address_misalign (if0.instruction_address_misalign)
    );

    // Bind assertion module to DUT
    bind LsbClear LsbClear_assertion #(.WIDTH(WIDTH)) assert_inst (
        .clk                          (LsbClear_tb_top.clk),
        .alu_result                   (alu_result),
        .alu_op                       (alu_op),
        .jalr_pc                      (jalr_pc),
        .instruction_address_misalign (instruction_address_misalign)
    );

    initial begin
        uvm_config_db #(virtual LsbClear_if #(WIDTH))::set(null, "uvm_test_top.*", "vif", if0);
        run_test();
    end
endmodule
