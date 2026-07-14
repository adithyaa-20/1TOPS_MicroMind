`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import boot_rom_pkg::*;

module boot_tb_top;

    
    parameter int    ADDR_WIDTH        = 10;
    parameter int    ADDR_DECODE_CHECK = 0;
    parameter string ROM_INIT_FILE     = "bootloader.hex";

    
    logic clk;
    logic rst_n;

    initial clk = 1'b0;
    always #5 clk = ~clk;   // 100 MHz

    initial begin
        rst_n = 1'b0;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
    end

    
    boot_rom_if #(.ADDR_DECODE_CHECK(ADDR_DECODE_CHECK)) axi_if (.clk(clk), .rst_n(rst_n));

    boot_rom #(
        .DATA_WIDTH        (32),
        .ADDR_WIDTH        (ADDR_WIDTH),
        .ROM_INIT_FILE     (ROM_INIT_FILE),
        .ADDR_DECODE_CHECK (ADDR_DECODE_CHECK)
    ) dut (
        .clk           (clk),
        .rst_n         (rst_n),

        .s_axi_araddr  (axi_if.araddr),
        .s_axi_arprot  (axi_if.arprot),
        .s_axi_arvalid (axi_if.arvalid),
        .s_axi_arready (axi_if.arready),

        .s_axi_rdata   (axi_if.rdata),
        .s_axi_rresp   (axi_if.rresp),
        .s_axi_rvalid  (axi_if.rvalid),
        .s_axi_rready  (axi_if.rready),

        .s_axi_awaddr  (axi_if.awaddr),
        .s_axi_awprot  (axi_if.awprot),
        .s_axi_awvalid (axi_if.awvalid),
        .s_axi_awready (axi_if.awready),

        .s_axi_wdata   (axi_if.wdata),
        .s_axi_wstrb   (axi_if.wstrb),
        .s_axi_wvalid  (axi_if.wvalid),
        .s_axi_wready  (axi_if.wready),

        .s_axi_bresp   (axi_if.bresp),
        .s_axi_bvalid  (axi_if.bvalid),
        .s_axi_bready  (axi_if.bready)
    );

    
    initial begin
        uvm_config_db #(virtual boot_rom_if.master_mp)::set(null, "*", "vif", axi_if);
        uvm_config_db #(virtual boot_rom_if.monitor_mp)::set(null, "*", "vif", axi_if);
        run_test();
    end
    
    // VCS coverage off
    initial begin
        if ($test$plusargs("DUMP_WAVES")) begin
            $dumpfile("waves.vcd");
            $dumpvars(0, boot_tb_top);
        end
    end
    // VCS coverage on
endmodule : boot_tb_top

