// =====================================================================
// hdl_top.sv
// Synthesizable top: DUT (soc_nocore) + axi_lite_if.
// Struct <-> interface conversion happens here (assumes PULP-style
// axi_lite_req_t/resp_t field naming — verify against core_memory_pkg
// and adjust the assign block below if field names differ).
// =====================================================================

`timescale 1ns/1ps
`include "uvm_macros.svh"
`include "soc_defines.vh"

module hdl_top
    import uvm_pkg::*;
    import core_memory_pkg::*;
();

    // ------------------------------------------------------------
    // Clock / reset
    // ------------------------------------------------------------
    logic clk;
    logic rst_n;

    initial clk = 0;
    always #5 clk = ~clk;   // 100 MHz

    initial begin
        rst_n = 0;
        repeat (5) @(posedge clk);
        rst_n = 1;
    end

    // ------------------------------------------------------------
    // AXI-Lite interface — connects to UVM master agent (data bus)
    // ------------------------------------------------------------
    axi_lite_if #(
        .ADDR_WIDTH ( 32 ),
        .DATA_WIDTH ( 32 )
    ) data_axi_lite_vif (
        .clk_i  ( clk   ),
        .rst_ni ( rst_n )
    );

    // ------------------------------------------------------------
    // Struct <-> interface glue for the data bus (driven by agent)
    // ------------------------------------------------------------
    axi_lite_req_t  data_req;
    axi_lite_resp_t data_resp;

    // Interface -> struct (request, driven by UVM driver into if, read here)
    assign data_req.aw.addr  = data_axi_lite_vif.awaddr;
    assign data_req.aw.prot  = axi_pkg::prot_t'(3'b000);
    assign data_req.aw_valid = data_axi_lite_vif.awvalid;
    assign data_req.w.data   = data_axi_lite_vif.wdata;
    assign data_req.w.strb   = data_axi_lite_vif.wstrb;
    assign data_req.w_valid  = data_axi_lite_vif.wvalid;
    assign data_req.b_ready  = data_axi_lite_vif.bready;
    assign data_req.ar.addr  = data_axi_lite_vif.araddr;
    assign data_req.ar.prot  = axi_pkg::prot_t'(3'b000);
    assign data_req.ar_valid = data_axi_lite_vif.arvalid;
    assign data_req.r_ready  = data_axi_lite_vif.rready;

    // Struct -> interface (response, driven by DUT, read by monitor/driver)
    assign data_axi_lite_vif.awready = data_resp.aw_ready;
    assign data_axi_lite_vif.wready  = data_resp.w_ready;
    assign data_axi_lite_vif.bresp   = data_resp.b.resp;
    assign data_axi_lite_vif.bvalid  = data_resp.b_valid;
    assign data_axi_lite_vif.arready = data_resp.ar_ready;
    assign data_axi_lite_vif.rdata   = data_resp.r.data;
    assign data_axi_lite_vif.rresp   = data_resp.r.resp;
    assign data_axi_lite_vif.rvalid  = data_resp.r_valid;

    // ------------------------------------------------------------
    // Instruction bus tied off (not driven in this phase)
    // ------------------------------------------------------------
    axi_lite_req_t  instr_req;
    axi_lite_resp_t instr_resp;
    assign instr_req = '0;

    // ------------------------------------------------------------
    // Peripheral pin-level IO tied off / looped back (extend as
    // UART/GPIO/SPI/I2C VIPs get hooked in)
    // ------------------------------------------------------------
    logic        uart_rx, uart_tx;
    logic [31:0] gpio_in, gpio_out, gpio_tx_en;
    logic        spi_clk, spi_csn0, spi_sdo0, spi_sdi0;
    logic        i2c_scl_i, i2c_scl_o, i2c_scl_oe;
    logic        i2c_sda_i, i2c_sda_o, i2c_sda_oe;

    assign uart_rx   = 1'b1;
    assign gpio_in   = '0;
    assign spi_sdi0  = 1'b0;
    assign i2c_scl_i = 1'b1;
    assign i2c_sda_i = 1'b1;

    // ------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------
    soc_nocore #(
        .GPIO_WIDTH ( 32 )
    ) dut (
        .clk_i              ( clk        ),
        .rst_ni             ( rst_n      ),
        .test_i             ( 1'b0       ),
        .rtc_i              ( clk        ),   // TODO: separate slow rtc clk if needed

        .instr_req_i        ( instr_req  ),
        .instr_resp_o       ( instr_resp ),

        .data_req_i         ( data_req   ),
        .data_resp_o        ( data_resp  ),

        .plic_irq_o         (            ),
        .plic_irq_id_o      (            ),
        .clint_timer_irq_o  (            ),
        .clint_ipi_o        (            ),

        .uart_rx_i          ( uart_rx    ),
        .uart_tx_o          ( uart_tx    ),

        .gpio_in_i          ( gpio_in    ),
        .gpio_out_o         ( gpio_out   ),
        .gpio_tx_en_o       ( gpio_tx_en ),

        .spi_clk_o          ( spi_clk    ),
        .spi_csn0_o         ( spi_csn0   ),
        .spi_sdo0_o         ( spi_sdo0   ),
        .spi_sdi0_i         ( spi_sdi0   ),

        .i2c_scl_i          ( i2c_scl_i  ),
        .i2c_scl_o          ( i2c_scl_o  ),
        .i2c_scl_oe_o       ( i2c_scl_oe ),
        .i2c_sda_i          ( i2c_sda_i  ),
        .i2c_sda_o          ( i2c_sda_o  ),
        .i2c_sda_oe_o       ( i2c_sda_oe )
    );

    // ------------------------------------------------------------
    // Expose virtual interface handle to UVM (set in hvl_top)
    // ------------------------------------------------------------
    initial begin
        uvm_config_db#(virtual axi_lite_if)::set(
            null, "uvm_test_top", "data_axi_lite_vif", data_axi_lite_vif
        );
    end

endmodule
