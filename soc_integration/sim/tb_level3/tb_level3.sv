`timescale 1ns/1ps
module tb_level3;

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

    // Peripheral I/O
    logic        uart_tx;
    logic [31:0] gpio_out, gpio_tx_en;
    logic        spi_clk, spi_csn0, spi_sdo0;
    logic        i2c_scl_o, i2c_scl_oe;
    logic        i2c_sda_o, i2c_sda_oe;

    // Interrupt outputs
    logic        plic_irq;
    logic [5:0]  plic_irq_id;
    logic [1:0]  clint_timer_irq;
    logic [1:0]  clint_ipi;

    // RTC for CLINT
    logic        rtc;

    // ----------------------------------------------------------------
    // DUT
    // ----------------------------------------------------------------
    peripheral_subsystem dut (
        .clk_i             (clk),
        .rst_ni            (rst_n),
        .testmode_i        (1'b0),
        .rtc_i             (rtc),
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

    // RTC — toggle every 50 ns (10 MHz fast sim RTC)
    initial rtc = 0;
    always #50 rtc = ~rtc;

    // ----------------------------------------------------------------
    // Counters
    // ----------------------------------------------------------------
    int pass_count = 0;
    int fail_count = 0;

    // ----------------------------------------------------------------
    // Task — APB write
    // ----------------------------------------------------------------
    task automatic apb_write(
        input [31:0] addr,
        input [31:0] data,
        input string label
    );
        @(posedge clk); #1;
        apb_paddr   = addr;
        apb_pwdata  = data;
        apb_pwrite  = 1;
        apb_psel    = 1;
        apb_penable = 0;
        @(posedge clk); #1;
        apb_penable = 1;
        while (!apb_pready) @(posedge clk);
        if (apb_pslverr)
            $display("WARN [%s] write 0x%08h=0x%08h got pslverr", label, addr, data);
        @(posedge clk); #1;
        apb_psel    = 0;
        apb_penable = 0;
        apb_pwrite  = 0;
    endtask

    // ----------------------------------------------------------------
    // Task — APB read
    // ----------------------------------------------------------------
    task automatic apb_read(
        input  [31:0] addr,
        output [31:0] rdata,
        input  string label
    );
        @(posedge clk); #1;
        apb_paddr   = addr;
        apb_pwrite  = 0;
        apb_psel    = 1;
        apb_penable = 0;
        @(posedge clk); #1;
        apb_penable = 1;
        @(posedge clk); #1;
        while (!apb_pready) begin
            @(posedge clk); #1;
        end
        rdata = apb_prdata;
        if (apb_pslverr)
            $display("WARN [%s] read 0x%08h got pslverr", label, addr);
        apb_psel    = 0;
        apb_penable = 0;
    endtask

    // ----------------------------------------------------------------
    // Tasks — poll DUT outputs directly (no ref/input port needed)
    // ----------------------------------------------------------------
    task automatic wait_for_plic_irq(
        input  string  label,
        input  int     timeout_cycles,
        output logic   timed_out
    );
        int i;
        timed_out = 1;
        for (i = 0; i < timeout_cycles; i++) begin
            @(posedge clk);
            if (plic_irq) begin
                timed_out = 0;
                return;
            end
        end
    endtask

    task automatic wait_for_clint_timer(
        input  string  label,
        input  int     timeout_cycles,
        output logic   timed_out
    );
        int i;
        timed_out = 1;
        for (i = 0; i < timeout_cycles; i++) begin
            @(posedge clk);
            if (clint_timer_irq[0]) begin
                timed_out = 0;
                return;
            end
        end
    endtask

    // ----------------------------------------------------------------
    // Task — check and report
    // ----------------------------------------------------------------
    task automatic check_irq(
        input string label,
        input logic  got,
        input logic  exp
    );
        if (got === exp) begin
            $display("PASS [%s] irq=%b (expected %b)", label, got, exp);
            pass_count++;
        end else begin
            $display("FAIL [%s] irq=%b (expected %b)", label, got, exp);
            fail_count++;
        end
    endtask

    // ----------------------------------------------------------------
    // Main test
    // ----------------------------------------------------------------
    logic        timed_out;
    logic [31:0] rdata;

    initial begin
        $dumpfile("tb_level3.vcd");
        $dumpvars(0, tb_level3);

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
        $display("  Level 3 — Interrupt Flow Test");
        $display("================================================");

        // ============================================================
        // TEST 1 — CLINT IPI (software interrupt)
        // Write MSIP[0]=1 → clint_ipi[0] asserts
        // Write MSIP[0]=0 → clint_ipi[0] deasserts
        // ============================================================
        $display("------------------------------------------------");
        $display("  Test 1 — CLINT IPI (Software Interrupt)");
        $display("------------------------------------------------");

        apb_write(32'h3001_0000, 32'h0000_0001, "MSIP SET");
        repeat(2) @(posedge clk);
        check_irq("CLINT IPI ASSERT", clint_ipi[0], 1'b1);

        apb_write(32'h3001_0000, 32'h0000_0000, "MSIP CLR");
        repeat(2) @(posedge clk);
        check_irq("CLINT IPI DEASSERT", clint_ipi[0], 1'b0);

        // ============================================================
        // TEST 2 — CLINT Timer IRQ
        //
        // mtime increments on RTC edges (every 50 ns = every 5 clocks).
        // mtime starts at 0 after reset.
        // Write mtimecmp = {HI=0, LO=20} so fire when mtime reaches 20.
        // ============================================================
        $display("------------------------------------------------");
        $display("  Test 2 — CLINT Timer IRQ");
        $display("------------------------------------------------");

        // Write HI=0 first so full 64-bit compare = 0x0000_0000_0000_0014
        apb_write(32'h3001_4004, 32'h0000_0000, "MTIMECMP_HI");
        apb_write(32'h3001_4000, 32'h0000_0014, "MTIMECMP_LO");

        wait_for_clint_timer("CLINT TIMER", 5000, timed_out);
        if (!timed_out) begin
            $display("PASS [CLINT TIMER IRQ] asserted after mtime >= mtimecmp");
            pass_count++;
        end else begin
            $display("FAIL [CLINT TIMER IRQ] timed out — irq never asserted");
            fail_count++;
        end

        // Clear: set mtimecmp to max so timer IRQ drops
        apb_write(32'h3001_4000, 32'hFFFF_FFFF, "MTIMECMP_CLR_LO");
        apb_write(32'h3001_4004, 32'hFFFF_FFFF, "MTIMECMP_CLR_HI");
        repeat(5) @(posedge clk);
        check_irq("CLINT TIMER DEASSERT", clint_timer_irq[0], 1'b0);

        // ============================================================
        // TEST 3 — Timer0 CMP match → PLIC
        //
        // From peripheral_subsystem.sv:
        //   intr_src[6] = timer_irq[0] = Timer0 OVERFLOW
        //   intr_src[7] = timer_irq[1] = Timer0 COMPARE MATCH  ← this test
        //
        // From timer.sv:
        //   irq_o[1] fires when REG_TIMER == REG_CMP and CMP != 0
        //   Timer resets to 0 after CMP match or overflow
        //
        // PLIC addressing rules (from rv_plic_reg_pkg.sv):
        //   PRIO_N offset = 0x008 + N*4  (N = intr_src bit index, 0-based)
        //   IE0 bit N     = enables intr_src[N]
        //   PLIC claim returns 1-based source ID = N+1 (source 0 = no IRQ)
        //
        // intr_src[7] → PRIO7 at 0x3000_5024, IE0 bit 7 = 0x80, claim = 8
        //
        // Timer0 register map (PADDR[4]=0, PADDR[3:2] = reg select):
        //   REG_TIMER = 0x3000_4000
        //   REG_CTRL  = 0x3000_4004
        //   REG_CMP   = 0x3000_4008
        // ============================================================
        $display("------------------------------------------------");
        $display("  Test 3 — Timer0 CMP match → PLIC (intr_src[7], claim=8)");
        $display("------------------------------------------------");

        // Configure PLIC: PRIO7 enables intr_src[7], IE0 bit 7, threshold=0
        apb_write(32'h3000_5024, 32'h0000_0001, "PLIC PRIO7");
        apb_write(32'h3000_5088, 32'h0000_0080, "PLIC IE0 BIT7");
        apb_write(32'h3000_508C, 32'h0000_0000, "PLIC THR0");

        // Set Timer0 CMP = 10 (non-zero to enable compare IRQ)
        apb_write(32'h3000_4008, 32'h0000_000A, "TIMER0 CMP");

        // Enable Timer0 (CTRL bit 0 = enable)
        apb_write(32'h3000_4004, 32'h0000_0001, "TIMER0 ENABLE");

        // Wait for PLIC IRQ
        wait_for_plic_irq("PLIC IRQ T0CMP", 5000, timed_out);
        if (!timed_out) begin
            $display("PASS [PLIC IRQ ASSERT] plic_irq_o=1 after Timer0 CMP match");
            pass_count++;
        end else begin
            $display("FAIL [PLIC IRQ ASSERT] timed out — plic_irq_o never asserted");
            fail_count++;
        end

        // Read PLIC CLAIM — intr_src[7] → 1-based ID = 8
        apb_read(32'h3000_5090, rdata, "PLIC CLAIM T0CMP");
        if (rdata == 32'd8) begin
            $display("PASS [PLIC CLAIM T0CMP] returned source ID = %0d (expect 8)", rdata);
            pass_count++;
        end else begin
            $display("FAIL [PLIC CLAIM T0CMP] returned source ID = %0d (expect 8)", rdata);
            fail_count++;
        end

        // Disable Timer0 before completing to stop re-trigger
        apb_write(32'h3000_4004, 32'h0000_0000, "TIMER0 DISABLE");
        // Clear CMP to suppress any latched overflow
        apb_write(32'h3000_4008, 32'h0000_0000, "TIMER0 CMP CLR");

        // Write PLIC COMPLETE with 1-based ID = 8
        apb_write(32'h3000_5090, 32'h0000_0008, "PLIC COMPLETE T0CMP");
        repeat(5) @(posedge clk);
        check_irq("PLIC IRQ DEASSERT T0CMP", plic_irq, 1'b0);

        // ============================================================
        // TEST 4 — Timer1 overflow → PLIC
        //
        // From peripheral_subsystem.sv:
        //   intr_src[8] = timer_irq[2] = Timer1 OVERFLOW  ← this test
        //   intr_src[9] = timer_irq[3] = Timer1 COMPARE
        //
        // intr_src[8] → PRIO8 at 0x3000_5028, IE0 bit 8 = 0x100, claim = 9
        //
        // Timer1 register map (PADDR[4]=1, PADDR[3:2] = reg select):
        //   REG_TIMER = 0x3000_4010
        //   REG_CTRL  = 0x3000_4014
        //   REG_CMP   = 0x3000_4018
        //
        // Set CMP=0 to disable compare IRQ (timer.sv: CMP!=0 needed to fire).
        // Preload counter near 0xFFFFFFFF so overflow fires quickly.
        // ============================================================
        $display("------------------------------------------------");
        $display("  Test 4 — Timer1 Overflow → PLIC (intr_src[8], claim=9)");
        $display("------------------------------------------------");

        // Configure PLIC: PRIO8 enables intr_src[8], IE0 bit 8, threshold=0
        apb_write(32'h3000_5028, 32'h0000_0001, "PLIC PRIO8");
        apb_write(32'h3000_5088, 32'h0000_0100, "PLIC IE0 BIT8");
        apb_write(32'h3000_508C, 32'h0000_0000, "PLIC THR0");

        // Set Timer1 CMP=0 to DISABLE compare IRQ (CMP!=0 needed to fire)
        apb_write(32'h3000_4018, 32'h0000_0000, "TIMER1 CMP DISABLE");

        // Load Timer1 counter near overflow so it wraps quickly
        apb_write(32'h3000_4010, 32'hFFFF_FFF0, "TIMER1 COUNTER");

        // Enable Timer1
        apb_write(32'h3000_4014, 32'h0000_0001, "TIMER1 ENABLE");

        // Wait for PLIC IRQ
        wait_for_plic_irq("PLIC IRQ T1OVF", 5000, timed_out);
        if (!timed_out) begin
            $display("PASS [TIMER1 OVF → PLIC] plic_irq_o=1 after Timer1 overflow");
            pass_count++;
        end else begin
            $display("FAIL [TIMER1 OVF → PLIC] timed out — plic_irq_o never asserted");
            fail_count++;
        end

        // Read PLIC CLAIM — intr_src[8] → 1-based ID = 9
        apb_read(32'h3000_5090, rdata, "PLIC CLAIM T1OVF");
        if (rdata == 32'd9) begin
            $display("PASS [PLIC CLAIM T1OVF] returned source ID = %0d (expect 9)", rdata);
            pass_count++;
        end else begin
            $display("FAIL [PLIC CLAIM T1OVF] returned source ID = %0d (expect 9)", rdata);
            fail_count++;
        end

        // Disable Timer1, complete interrupt with 1-based ID = 9
        apb_write(32'h3000_4014, 32'h0000_0000, "TIMER1 DISABLE");
        apb_write(32'h3000_5090, 32'h0000_0009, "PLIC COMPLETE T1OVF");
        repeat(5) @(posedge clk);
        check_irq("PLIC IRQ DEASSERT T1OVF", plic_irq, 1'b0);

        // ============================================================
        // TEST 5 — No-spurious-IRQ: clear all enables, confirm quiet
        // ============================================================
        $display("------------------------------------------------");
        $display("  Test 5 — PLIC No-Spurious-IRQ Check");
        $display("------------------------------------------------");

        apb_write(32'h3000_5088, 32'h0000_0000, "PLIC IE0 CLR");
        repeat(10) @(posedge clk);
        check_irq("PLIC NO SPURIOUS IRQ", plic_irq, 1'b0);

        // ============================================================
        // SUMMARY
        // ============================================================
        $display("================================================");
        $display("  PASSED : %0d", pass_count);
        $display("  FAILED : %0d", fail_count);
        $display("================================================");
        if (fail_count == 0)
            $display("  >> ALL TESTS PASSED <<");
        else
            $display("  >> SOME TESTS FAILED — check above <<");
        $display("================================================");

        repeat(10) @(posedge clk);
        $finish;
    end

    // ----------------------------------------------------------------
    // Watchdog — 2 ms
    // ----------------------------------------------------------------
    initial begin
        #2_000_000;
        $display("FATAL: simulation timeout at %0t", $time);
        $finish;
    end

endmodule
