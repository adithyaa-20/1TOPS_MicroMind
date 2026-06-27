`timescale 1ns/1ps

module tb_addr_decode;

    // ----------------------------------------------------------------
    // DUT signals
    // ----------------------------------------------------------------
    logic        clk, rst_n;
    logic [31:0] apb_paddr;
    logic        apb_psel, apb_penable, apb_pwrite;
    logic [31:0] apb_pwdata;
    logic [31:0] apb_prdata;
    logic        apb_pready;
    logic        apb_pslverr;

    // Unused outputs
    logic        uart_tx;
    logic [31:0] gpio_out, gpio_tx_en;
    logic        spi_clk, spi_csn0, spi_sdo0;
    logic        i2c_scl_o, i2c_scl_oe;
    logic        i2c_sda_o, i2c_sda_oe;
    logic        plic_irq;
    logic [5:0]  plic_irq_id;
    logic [1:0]  clint_timer_irq, clint_ipi;

    // ----------------------------------------------------------------
    // DUT
    // ----------------------------------------------------------------
    peripheral_subsystem dut (
        .clk_i             (clk),
        .rst_ni            (rst_n),
        .testmode_i        (1'b0),
        .rtc_i             (1'b0),
        .apb_paddr_i       (apb_paddr),
        .apb_pwdata_i      (apb_pwdata),
        .apb_pwrite_i      (apb_pwrite),
        .apb_psel_i        (apb_psel),
        .apb_penable_i     (apb_penable),
        .apb_prdata_o      (apb_prdata),
        .apb_pready_o      (apb_pready),
        .apb_pslverr_o     (apb_pslverr),
        .uart_rx_i         (1'b1),
        .uart_tx_o         (uart_tx),
        .gpio_in_i         (32'h0),
        .gpio_out_o        (gpio_out),
        .gpio_tx_en_o      (gpio_tx_en),
        .spi_sdi0_i        (1'b0),
        .spi_clk_o         (spi_clk),
        .spi_csn0_o        (spi_csn0),
        .spi_sdo0_o        (spi_sdo0),
        .i2c_scl_i         (1'b1),
        .i2c_scl_o         (i2c_scl_o),
        .i2c_scl_oe_o      (i2c_scl_oe),
        .i2c_sda_i         (1'b1),
        .i2c_sda_o         (i2c_sda_o),
        .i2c_sda_oe_o      (i2c_sda_oe),
        .plic_irq_o        (plic_irq),
        .plic_irq_id_o     (plic_irq_id),
        .clint_timer_irq_o (clint_timer_irq),
        .clint_ipi_o       (clint_ipi)
    );

    // ----------------------------------------------------------------
    // Clock — 100 MHz
    // ----------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // ----------------------------------------------------------------
    // Counters
    // ----------------------------------------------------------------
    int pass_count = 0;
    int fail_count = 0;

    // ----------------------------------------------------------------
    // Task — check address decode
    // ----------------------------------------------------------------
    task automatic check_decode(
        input [31:0] addr,
        input        exp_uart, exp_gpio, exp_spi,
                     exp_i2c, exp_timer, exp_plic, exp_clint,
        input string label
    );
        apb_paddr = addr;
        apb_psel  = 1;
        apb_pwrite = 0;
        apb_penable = 0;
        #2; // let combinational logic settle

        // Check all 7 sel signals
        if (dut.sel_uart !== exp_uart) begin
            $display("FAIL [%s] sel_uart  got=%b exp=%b", label, dut.sel_uart,  exp_uart);
            fail_count++;
        end else pass_count++;

        if (dut.sel_gpio !== exp_gpio) begin
            $display("FAIL [%s] sel_gpio  got=%b exp=%b", label, dut.sel_gpio,  exp_gpio);
            fail_count++;
        end else pass_count++;

        if (dut.sel_spi !== exp_spi) begin
            $display("FAIL [%s] sel_spi   got=%b exp=%b", label, dut.sel_spi,   exp_spi);
            fail_count++;
        end else pass_count++;

        if (dut.sel_i2c !== exp_i2c) begin
            $display("FAIL [%s] sel_i2c   got=%b exp=%b", label, dut.sel_i2c,   exp_i2c);
            fail_count++;
        end else pass_count++;

        if (dut.sel_timer !== exp_timer) begin
            $display("FAIL [%s] sel_timer got=%b exp=%b", label, dut.sel_timer, exp_timer);
            fail_count++;
        end else pass_count++;

        if (dut.sel_plic !== exp_plic) begin
            $display("FAIL [%s] sel_plic  got=%b exp=%b", label, dut.sel_plic,  exp_plic);
            fail_count++;
        end else pass_count++;

        if (dut.sel_clint !== exp_clint) begin
            $display("FAIL [%s] sel_clint got=%b exp=%b", label, dut.sel_clint, exp_clint);
            fail_count++;
        end else pass_count++;

        $display("     [%s] addr=0x%08h uart=%b gpio=%b spi=%b i2c=%b timer=%b plic=%b clint=%b",
            label, addr,
            dut.sel_uart, dut.sel_gpio, dut.sel_spi, dut.sel_i2c,
            dut.sel_timer, dut.sel_plic, dut.sel_clint);

        apb_psel = 0;
        #2;
    endtask

    // ----------------------------------------------------------------
    // Task — check default pready
    // ----------------------------------------------------------------
    task automatic check_default(input [31:0] addr, input string label);
        apb_paddr   = addr;
        apb_psel    = 1;
        apb_penable = 1;
        apb_pwrite  = 0;
        #2;
        if (apb_pready !== 1'b1) begin
            $display("FAIL [%s] default pready got=%b exp=1", label, apb_pready);
            fail_count++;
        end else begin
            $display("PASS [%s] default pready=1 at addr=0x%08h", label, addr);
            pass_count++;
        end
        apb_psel    = 0;
        apb_penable = 0;
        #2;
    endtask

    // ----------------------------------------------------------------
    // Main test
    // ----------------------------------------------------------------
    initial begin
        $dumpfile("tb_addr_decode.vcd");
        $dumpvars(0, tb_addr_decode);

        // Init
        rst_n       = 0;
        apb_psel    = 0;
        apb_penable = 0;
        apb_pwrite  = 0;
        apb_paddr   = 32'h0;
        apb_pwdata  = 32'h0;

        repeat(5) @(posedge clk);
        rst_n = 1;
        repeat(2) @(posedge clk);

        $display("================================================");
        $display("  Level 1 — Address Decode Test");
        $display("================================================");
        $display("  addr        uart gpio spi i2c timer plic clint");
        $display("------------------------------------------------");

        // UART window — 0x3000_0000 to 0x3000_0FFF
        check_decode(32'h3000_0000, 1,0,0,0,0,0,0, "UART base ");
        check_decode(32'h3000_0800, 1,0,0,0,0,0,0, "UART mid  ");
        check_decode(32'h3000_0FFF, 1,0,0,0,0,0,0, "UART end  ");

        // GPIO window — 0x3000_1000 to 0x3000_1FFF
        check_decode(32'h3000_1000, 0,1,0,0,0,0,0, "GPIO base ");
        check_decode(32'h3000_1FFF, 0,1,0,0,0,0,0, "GPIO end  ");

        // SPI window — 0x3000_2000 to 0x3000_2FFF
        check_decode(32'h3000_2000, 0,0,1,0,0,0,0, "SPI  base ");
        check_decode(32'h3000_2FFF, 0,0,1,0,0,0,0, "SPI  end  ");

        // I2C window — 0x3000_3000 to 0x3000_3FFF
        check_decode(32'h3000_3000, 0,0,0,1,0,0,0, "I2C  base ");
        check_decode(32'h3000_3FFF, 0,0,0,1,0,0,0, "I2C  end  ");

        // Timer window — 0x3000_4000 to 0x3000_4FFF
        check_decode(32'h3000_4000, 0,0,0,0,1,0,0, "TMR  base ");
        check_decode(32'h3000_4FFF, 0,0,0,0,1,0,0, "TMR  end  ");

        // PLIC window — 0x3000_5000 to 0x3000_5FFF
        check_decode(32'h3000_5000, 0,0,0,0,0,1,0, "PLIC base ");
        check_decode(32'h3000_5FFF, 0,0,0,0,0,1,0, "PLIC end  ");

        // CLINT window — 0x3001_0000 to 0x3001_BFFF
        check_decode(32'h3001_0000, 0,0,0,0,0,0,1, "CLNT base ");
        check_decode(32'h3001_8000, 0,0,0,0,0,0,1, "CLNT mid  ");
        check_decode(32'h3001_BFFF, 0,0,0,0,0,0,1, "CLNT end  ");

        // Out of range — all sel must be 0
        check_decode(32'h2FFF_FFFF, 0,0,0,0,0,0,0, "BELOW     ");
        check_decode(32'h3000_6000, 0,0,0,0,0,0,0, "GAP       ");
        check_decode(32'h3002_0000, 0,0,0,0,0,0,0, "ABOVE     ");
        check_decode(32'h0000_0000, 0,0,0,0,0,0,0, "ZERO      ");

        // Default pready — bus must not hang on unknown address
        $display("------------------------------------------------");
        $display("  Default pready check");
        $display("------------------------------------------------");
        check_default(32'h2FFF_FFFF, "below range");
        check_default(32'h3002_0000, "above range");
        check_default(32'h3000_6000, "gap address");

        // Summary
        $display("================================================");
        $display("  PASSED : %0d", pass_count);
        $display("  FAILED : %0d", fail_count);
        $display("================================================");
        if (fail_count == 0)
            $display("  >> ALL TESTS PASSED <<");
        else
            $display("  >> SOME TESTS FAILED — see lines above <<");
        $display("================================================");

        $finish;
    end

endmodule
