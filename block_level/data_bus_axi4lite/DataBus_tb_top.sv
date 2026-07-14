//=============================================================
// DataBus_tb_top.sv
// Top-level: includes the DUT and every TB file directly (this
// file is the sole compilation unit vcs is pointed at besides
// the shared riscv package), generates clk/reset, wires the FSM
// state backdoor probe + illegal-state force/release into the
// DUT, and starts run_test().
//=============================================================

`include "header.vh"
`include "DataBus_AXI4Lite.v"

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "DataBus_if.sv"
`include "DataBus_seq_item.sv"
`include "DataBus_sequencer.sv"
`include "DataBus_driver.sv"
`include "DataBus_monitor.sv"
`include "DataBus_agent.sv"
`include "DataBus_coverage.sv"
`include "DataBus_scoreboard.sv"
`include "DataBus_env.sv"
`include "DataBus_seq.sv"
`include "DataBus_assertion.sv"
`include "DataBus_test.sv"

module DataBus_tb_top;

    logic clk;

    DataBus_if dut_if();

    //---------------------------------------------------------
    // Clock generation
    //---------------------------------------------------------
    assign dut_if.clk = clk;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk; // 100 MHz
    end

    //---------------------------------------------------------
    // Power-on reset. Later, in-test asynchronous reset pulses
    // (TC_DIR_16) are driven directly onto dut_if.rst_n by the
    // driver's OP_ASYNC_RESET handler — the two never overlap in
    // time, so there's no multi-driver contention in simulation.
    //---------------------------------------------------------
    initial begin
        dut_if.rst_n = 1'b0;
        repeat (5) @(posedge clk);
        dut_if.rst_n = 1'b1;
    end

    //---------------------------------------------------------
    // FSM-state backdoor probe (for CG01 coverage) and
    // illegal-state force/release (for TC_DIR_17 / TC_ILL_03).
    // Force/release are synchronized to the clock (not to
    // force_state_en's raw transition, which lands right after
    // a clocking-block posedge and can race the DUT's own
    // always @(posedge clk) recovery attempt on the following
    // edge). Releasing on negedge clk instead guarantees the
    // release completes mid-cycle, well before the next posedge's
    // active region, so the DUT's own recovery logic gets an
    // uncontested clock edge to actually take effect -- this is
    // what A11_legal_state_recovery requires.
    //---------------------------------------------------------
    assign dut_if.dut_state = DUT.state;

    reg state_is_forced;

    initial state_is_forced = 1'b0;

    always @(posedge clk) begin
        if (dut_if.force_state_en && !state_is_forced) begin
            force DUT.state = dut_if.force_state_val;
            state_is_forced <= 1'b1;
        end
    end

    always @(negedge clk) begin
        if (!dut_if.force_state_en && state_is_forced) begin
            release DUT.state;
            state_is_forced <= 1'b0;
        end
    end

    //---------------------------------------------------------
    // DUT instantiation
    //---------------------------------------------------------
    DataBus_AXI4Lite #(
        .ADDR_WIDTH  (32),
        .DATA_WIDTH  (32),
        .STATE_WIDTH (3)
    ) DUT (
        .clk         (dut_if.clk),
        .rst_n       (dut_if.rst_n),

        .mem_r       (dut_if.mem_r),
        .mem_wr      (dut_if.mem_wr),
        .funct3      (dut_if.funct3),
        .alu_result  (dut_if.alu_result),
        .rd2         (dut_if.rd2),

        .load_data   (dut_if.load_data),
        .stall_d     (dut_if.stall_d),
        .load_fault  (dut_if.load_fault),
        .store_fault (dut_if.store_fault),

        .axi_araddr  (dut_if.axi_araddr),
        .axi_arvalid (dut_if.axi_arvalid),
        .axi_arready (dut_if.axi_arready),

        .axi_rdata   (dut_if.axi_rdata),
        .axi_rresp   (dut_if.axi_rresp),
        .axi_rvalid  (dut_if.axi_rvalid),
        .axi_rready  (dut_if.axi_rready),

        .axi_awaddr  (dut_if.axi_awaddr),
        .axi_awvalid (dut_if.axi_awvalid),
        .axi_awready (dut_if.axi_awready),

        .axi_wdata   (dut_if.axi_wdata),
        .axi_wstrb   (dut_if.axi_wstrb),
        .axi_wvalid  (dut_if.axi_wvalid),
        .axi_wready  (dut_if.axi_wready),

        .axi_bresp   (dut_if.axi_bresp),
        .axi_bvalid  (dut_if.axi_bvalid),
        .axi_bready  (dut_if.axi_bready)
    );

    //---------------------------------------------------------
    // UVM entry point
    //---------------------------------------------------------
    initial begin
        uvm_config_db#(virtual DataBus_if)::set(null, "*", "vif", dut_if);
        run_test();
    end

endmodule
