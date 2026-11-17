
`include "uvm_macros.svh"
import uvm_pkg::*;

`include "header.vh"

`include "DataBus_AXI4Lite_if.sv"
`include "DataBus_AXI4Lite_seq_item.sv"
`include "DataBus_AXI4Lite_sequencer.sv"
`include "DataBus_AXI4Lite_driver.sv"
`include "DataBus_AXI4Lite_monitor.sv"
`include "DataBus_AXI4Lite_agent.sv"
`include "DataBus_AXI4Lite_seq.sv"
`include "DataBus_AXI4Lite_coverage.sv"
`include "DataBus_AXI4Lite_scoreboard.sv"
`include "DataBus_AXI4Lite_env.sv"
`include "DataBus_AXI4Lite_test.sv"

module DataBus_AXI4Lite_tb_top;

    localparam integer ADDR_WIDTH  = 32;
    localparam integer DATA_WIDTH  = 32;
    localparam integer STATE_WIDTH = 3;

    //-----------------------------------------------------------
    // Clock / Reset
    //-----------------------------------------------------------
    logic clk;
    logic rst_n;

    initial clk = 1'b0;
    always #5 clk = ~clk; // 100MHz

    initial begin
        rst_n = 1'b0;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
    end

    //-----------------------------------------------------------
    // Interface
    //-----------------------------------------------------------
    DataBus_AXI4Lite_if vif(.clk(clk), .rst_n(rst_n));

    // whitebox FSM probe for the coverage collector
    assign vif.fsm_state = dut.state;
    assign vif.just_completed = dut.just_completed;

    //-----------------------------------------------------------
    // DUT
    //-----------------------------------------------------------
    DataBus_AXI4Lite #(
        .ADDR_WIDTH  (ADDR_WIDTH),
        .DATA_WIDTH  (DATA_WIDTH),
        .STATE_WIDTH (STATE_WIDTH)
    ) dut (
        .clk            (clk),
        .rst_n          (rst_n),

        .mem_r          (vif.mem_r),
        .mem_wr         (vif.mem_wr),
        .funct3         (vif.funct3),
        .alu_result     (vif.alu_result),
        .rd2            (vif.rd2),

        .load_data      (vif.load_data),
        .stall_d        (vif.stall_d),
        .load_fault     (vif.load_fault),
        .store_fault    (vif.store_fault),
        .misalign_load  (vif.misalign_load),
        .misalign_store (vif.misalign_store),

        .axi_araddr     (vif.axi_araddr),
        .axi_arvalid    (vif.axi_arvalid),
        .axi_arready    (vif.axi_arready),

        .axi_rdata      (vif.axi_rdata),
        .axi_rresp      (vif.axi_rresp),
        .axi_rvalid     (vif.axi_rvalid),
        .axi_rready     (vif.axi_rready),

        .axi_awaddr     (vif.axi_awaddr),
        .axi_awvalid    (vif.axi_awvalid),
        .axi_awready    (vif.axi_awready),

        .axi_wdata      (vif.axi_wdata),
        .axi_wstrb      (vif.axi_wstrb),
        .axi_wvalid     (vif.axi_wvalid),
        .axi_wready     (vif.axi_wready),

        .axi_bresp      (vif.axi_bresp),
        .axi_bvalid     (vif.axi_bvalid),
        .axi_bready     (vif.axi_bready)
    );

    //-----------------------------------------------------------
    // Assertions (parallel checker, same signals as DUT)
    //-----------------------------------------------------------
    DataBus_AXI4Lite_assertion #(
        .ADDR_WIDTH  (ADDR_WIDTH),
        .DATA_WIDTH  (DATA_WIDTH),
        .STATE_WIDTH (STATE_WIDTH)
    ) assertions (
        .clk             (clk),
        .rst_n           (rst_n),
        .mem_r           (vif.mem_r),
        .mem_wr          (vif.mem_wr),
        .funct3          (vif.funct3),
        .alu_result      (vif.alu_result),
        .stall_d         (vif.stall_d),
        .load_fault      (vif.load_fault),
        .store_fault     (vif.store_fault),
        .misalign_load   (vif.misalign_load),
        .misalign_store  (vif.misalign_store),
        .axi_araddr      (vif.axi_araddr),
        .axi_arvalid     (vif.axi_arvalid),
        .axi_arready     (vif.axi_arready),
        .axi_rvalid      (vif.axi_rvalid),
        .axi_rready      (vif.axi_rready),
        .axi_rresp       (vif.axi_rresp),
        .axi_awaddr      (vif.axi_awaddr),
        .axi_awvalid     (vif.axi_awvalid),
        .axi_awready     (vif.axi_awready),
        .axi_wdata       (vif.axi_wdata),
        .axi_wstrb       (vif.axi_wstrb),
        .axi_wvalid      (vif.axi_wvalid),
        .axi_wready      (vif.axi_wready),
        .axi_bvalid      (vif.axi_bvalid),
        .axi_bready      (vif.axi_bready),
        .axi_bresp       (vif.axi_bresp),
        .fsm_state       (vif.fsm_state)
    );

    //-----------------------------------------------------------
    // UVM config_db handoff + run_test
    //-----------------------------------------------------------
    initial begin
        uvm_config_db#(virtual DataBus_AXI4Lite_if.REQ_DRV)::set(null, "uvm_test_top.env.req_agt.*", "vif", vif);
        uvm_config_db#(virtual DataBus_AXI4Lite_if.AXI_DRV)::set(null, "uvm_test_top.env.axi_agt.*", "vif", vif);
        uvm_config_db#(virtual DataBus_AXI4Lite_if.MON)::set(null, "uvm_test_top.env.*", "vif", vif);

        run_test();
    end

    //-----------------------------------------------------------
    // Waveform dump
    //-----------------------------------------------------------
    initial begin
        $fsdbDumpfile("databus.fsdb");
        $fsdbDumpvars(0, DataBus_AXI4Lite_tb_top);
    end

endmodule
