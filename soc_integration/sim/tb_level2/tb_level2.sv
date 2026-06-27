`timescale 1ns/1ps

module tb_level2;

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
        .gpio_in_i         (32'hDEAD_BEEF),  // known value for read test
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
    // Task — proper 2-phase APB write
    // ----------------------------------------------------------------
    task automatic apb_write(
        input [31:0] addr,
        input [31:0] data,
        input string label
    );
        // Setup phase
        @(posedge clk); #1;
        apb_paddr   = addr;
        apb_pwdata  = data;
        apb_pwrite  = 1;
        apb_psel    = 1;
        apb_penable = 0;

        // Access phase
        @(posedge clk); #1;
        apb_penable = 1;

        // Wait for pready
        while (!apb_pready) @(posedge clk);

        // Check no error
        if (apb_pslverr)
            $display("WARN [%s] write 0x%08h=0x%08h got pslverr", label, addr, data);

        // Deassert
        @(posedge clk); #1;
        apb_psel    = 0;
        apb_penable = 0;
        apb_pwrite  = 0;
    endtask

    // ----------------------------------------------------------------
    // Task — proper 2-phase APB read
    // ----------------------------------------------------------------
    task automatic apb_read(
    input  [31:0] addr,
    output [31:0] rdata,
    input  string label
);
    // Setup phase
    @(posedge clk); #1;
    apb_paddr   = addr;
    apb_pwrite  = 0;
    apb_psel    = 1;
    apb_penable = 0;

    // Access phase
    @(posedge clk); #1;
    apb_penable = 1;

    // Wait at least one clock after penable before sampling
    // (pready may be high from setup phase — must ignore it)
    @(posedge clk); #1;
    while (!apb_pready) begin
        @(posedge clk); #1;
    end
    rdata = apb_prdata;

    // Check no error
    if (apb_pslverr)
        $display("WARN [%s] read 0x%08h got pslverr", label, addr);

    // Deassert
    apb_psel    = 0;
    apb_penable = 0;
endtask
    // ----------------------------------------------------------------
    // Task — write then read back and check
    // ----------------------------------------------------------------
    task automatic write_read_check(
        input [31:0] addr,
        input [31:0] wdata,
        input [31:0] mask,     // mask bits that are RW (some bits may be RO)
        input string label
    );
        logic [31:0] rdata;
        apb_write(addr, wdata, label);
        repeat(2) @(posedge clk);
        apb_read(addr, rdata, label);
        if ((rdata & mask) === (wdata & mask)) begin
            $display("PASS [%s] addr=0x%08h wrote=0x%08h read=0x%08h",
                     label, addr, wdata, rdata);
            pass_count++;
        end else begin
            $display("FAIL [%s] addr=0x%08h wrote=0x%08h read=0x%08h mask=0x%08h",
                     label, addr, wdata, rdata, mask);
            fail_count++;
        end
    endtask

    // ----------------------------------------------------------------
    // Task — read and check expected value
    // ----------------------------------------------------------------
    task automatic read_check(
        input [31:0] addr,
        input [31:0] exp,
        input [31:0] mask,
        input string label
    );
        logic [31:0] rdata;
        apb_read(addr, rdata, label);
        if ((rdata & mask) === (exp & mask)) begin
            $display("PASS [%s] addr=0x%08h read=0x%08h exp=0x%08h",
                     label, addr, rdata, exp);
            pass_count++;
        end else begin
            $display("FAIL [%s] addr=0x%08h read=0x%08h exp=0x%08h mask=0x%08h",
                     label, addr, rdata, exp, mask);
            fail_count++;
        end
    endtask

    // ----------------------------------------------------------------
    // Main test
    // ----------------------------------------------------------------
    initial begin
        $dumpfile("tb_level2.vcd");
        $dumpvars(0, tb_level2);

        // Init
        rst_n       = 0;
        apb_psel    = 0;
        apb_penable = 0;
        apb_pwrite  = 0;
        apb_paddr   = 32'h0;
        apb_pwdata  = 32'h0;

        repeat(10) @(posedge clk);
        rst_n = 1;
        repeat(5) @(posedge clk);

        $display("================================================");
        $display("  Level 2 — APB Register Transaction Test");
        $display("================================================");

        // ────────────────────────────────────────────────────────
        // UART — base 0x3000_0000
        // LCR at word offset 3 = byte offset 0xC
        // IER at word offset 1 = byte offset 0x4
        // Write LCR=0x03 (8N1), read back
        // Write IER=0x01 (RX interrupt enable), read back
        // ────────────────────────────────────────────────────────
        $display("------------------------------------------------");
        $display("  UART tests");
        $display("------------------------------------------------");
        // LCR: bits[1:0]=word length, bit[2]=stop, bit[3]=parity
        write_read_check(32'h3000_000C, 32'h03, 32'hFF, "UART LCR  ");
        // IER: bit[0]=RX, bit[1]=TX, bit[2]=RLS, bit[3]=MS
        write_read_check(32'h3000_0004, 32'h01, 32'h0F, "UART IER  ");

        // ────────────────────────────────────────────────────────
        // GPIO — base 0x3000_1000
        // GPIO_EN  offset=0x080  (output enable per pin)
        // GPIO_OUT offset=0x180  (output value)
        // GPIO_IN  offset=0x100  (input — read only, driven by gpio_in_i=0xDEADBEEF)
        // ────────────────────────────────────────────────────────
        $display("------------------------------------------------");
        $display("  GPIO tests");
        $display("------------------------------------------------");
        // Enable all pins as output
        write_read_check(32'h3000_1080, 32'hFFFF_FFFF, 32'hFFFF_FFFF, "GPIO EN   ");
        // Write output value
        write_read_check(32'h3000_1180, 32'hA5A5_A5A5, 32'hFFFF_FFFF, "GPIO OUT  ");
        // Read GPIO_IN — should reflect gpio_in_i=0xDEADBEEF
        // GPIO input goes through a synchronizer so wait a few cycles
        repeat(4) @(posedge clk);
        read_check(32'h3000_1100, 32'hDEAD_BEEF, 32'hFFFF_FFFF, "GPIO IN   ");

        // ────────────────────────────────────────────────────────
        // Timer — base 0x3000_4000
        // Timer 0: CTRL at +0x4, CMP at +0x8
        // Write CTRL to set prescaler, write CMP value
        // ────────────────────────────────────────────────────────
        $display("------------------------------------------------");
        $display("  Timer tests");
        $display("------------------------------------------------");
        // Write CMP register (safe to write before enabling)
        write_read_check(32'h3000_4008, 32'h0000_0064, 32'hFFFF_FFFF, "TIMER CMP ");
        // Write CTRL — prescaler bits only (don't enable yet)
        write_read_check(32'h3000_4004, 32'h0000_0010, 32'hFFFF_FFFF, "TIMER CTRL");

        // ────────────────────────────────────────────────────────
        // PLIC — base 0x3000_5000
        // PRIO1 at +0x00C  (source 1 = UART priority)
        // IE0   at +0x088  (enable register for target 0)
        // THR0  at +0x08C  (threshold for target 0)
        // ────────────────────────────────────────────────────────
        $display("------------------------------------------------");
        $display("  PLIC tests");
        $display("------------------------------------------------");
        // Set UART source (1) priority to 3
        write_read_check(32'h3000_500C, 32'h3, 32'h7, "PLIC PRIO1");
        // Enable source 1 (UART) for target 0 — bit 1
        write_read_check(32'h3000_5088, 32'h0000_0002, 32'hFFFF_FFFF, "PLIC IE0  ");
        // Set threshold to 0 (forward all above 0)
        write_read_check(32'h3000_508C, 32'h0, 32'h7, "PLIC THR0 ");

        // ────────────────────────────────────────────────────────
        // CLINT — base 0x3001_0000
        // MSIP_0    at +0x0000  (hart 0 software interrupt)
        // MTIMECMP  at +0x4000  (hart 0 timer compare low)
        // ────────────────────────────────────────────────────────
        $display("------------------------------------------------");
        $display("  CLINT tests");
        $display("------------------------------------------------");
        // Write mtimecmp low for hart 0
        write_read_check(32'h3001_4000, 32'hFFFF_FFFF, 32'hFFFF_FFFF, "CLINT TCMP");
        // Write msip for hart 0 — bit 0 only
        write_read_check(32'h3001_0000, 32'h1, 32'h1, "CLINT MSIP");
        // Check clint_ipi_o went high
        repeat(2) @(posedge clk);
        if (clint_ipi[0] === 1'b1) begin
            $display("PASS [CLINT IPI ] clint_ipi_o[0]=1 after msip write");
            pass_count++;
        end else begin
            $display("FAIL [CLINT IPI ] clint_ipi_o[0]=%b exp=1", clint_ipi[0]);
            fail_count++;
        end
        // Clear msip
        apb_write(32'h3001_0000, 32'h0, "CLINT MSIP CLR");
        repeat(2) @(posedge clk);
        if (clint_ipi[0] === 1'b0) begin
            $display("PASS [CLINT CLR ] clint_ipi_o[0]=0 after clear");
            pass_count++;
        end else begin
            $display("FAIL [CLINT CLR ] clint_ipi_o[0]=%b exp=0", clint_ipi[0]);
            fail_count++;
        end

        // ────────────────────────────────────────────────────────
        // Summary
        // ────────────────────────────────────────────────────────
        $display("================================================");
        $display("  PASSED : %0d", pass_count);
        $display("  FAILED : %0d", fail_count);
        $display("================================================");
        if (fail_count == 0)
            $display("  >> ALL TESTS PASSED <<");
        else
            $display("  >> SOME TESTS FAILED — check above <<");
        $display("================================================");

        $finish;
    end

endmodule
