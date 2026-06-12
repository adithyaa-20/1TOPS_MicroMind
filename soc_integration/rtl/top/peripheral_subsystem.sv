// peripheral_subsystem.sv
// SystemVerilog — all 7 peripherals: UART, GPIO, SPI, I2C, TIMER, PLIC, CLINT
// PLIC collects all peripheral IRQs internally and outputs single irq to core

`include "apb/typedef.svh"
`include "apb/assign.svh"

module peripheral_subsystem
  import apb_pkg::*;
(
    input  logic        clk_i,
    input  logic        rst_ni,
    input  logic        testmode_i,    // For CLINT
    input  logic        rtc_i,         // Real-time clock for CLINT (32.768 kHz)

    // Flat APB slave port — from AXI-Lite to APB bridge
    input  logic [31:0] apb_paddr_i,
    input  logic [31:0] apb_pwdata_i,
    input  logic        apb_pwrite_i,
    input  logic        apb_psel_i,
    input  logic        apb_penable_i,
    output logic [31:0] apb_prdata_o,
    output logic        apb_pready_o,
    output logic        apb_pslverr_o,

    // ── UART ──────────────────────────────────────────────────────────
    input  logic        uart_rx_i,
    output logic        uart_tx_o,

    // ── GPIO ──────────────────────────────────────────────────────────
    input  logic [31:0] gpio_in_i,
    output logic [31:0] gpio_out_o,
    output logic [31:0] gpio_tx_en_o,

    // ── SPI ───────────────────────────────────────────────────────────
    output logic        spi_clk_o,
    output logic        spi_csn0_o,
    output logic        spi_sdo0_o,
    input  logic        spi_sdi0_i,

    // ── I2C ───────────────────────────────────────────────────────────
    input  logic        i2c_scl_i,
    output logic        i2c_scl_o,
    output logic        i2c_scl_oe_o,
    input  logic        i2c_sda_i,
    output logic        i2c_sda_o,
    output logic        i2c_sda_oe_o,

    // ── PLIC outputs ──────────────────────────────────────────────────
    output logic        plic_irq_o,       // Single IRQ to core (from PLIC)
    output logic [5:0]  plic_irq_id_o,    // IRQ source ID ($clog2(32+1)=6)

    // ── CLINT outputs ─────────────────────────────────────────────────
    output logic [1:0]  clint_timer_irq_o, // Machine timer IRQ per core
    output logic [1:0]  clint_ipi_o        // Machine software IRQ per core
);

    // ----------------------------------------------------------------
    // APB typedef — for GPIO struct port
    // ----------------------------------------------------------------
    `APB_TYPEDEF_ALL(apb, logic [31:0], logic [31:0], logic [3:0])

    // ----------------------------------------------------------------
    // Address decode — combinational
    // ----------------------------------------------------------------
    logic sel_uart, sel_gpio, sel_spi, sel_i2c, sel_timer, sel_plic, sel_clint;

    always_comb begin
        sel_uart  = (apb_paddr_i >= 32'h3000_0000) && (apb_paddr_i <= 32'h3000_0FFF);
        sel_gpio  = (apb_paddr_i >= 32'h3000_1000) && (apb_paddr_i <= 32'h3000_1FFF);
        sel_spi   = (apb_paddr_i >= 32'h3000_2000) && (apb_paddr_i <= 32'h3000_2FFF);
        sel_i2c   = (apb_paddr_i >= 32'h3000_3000) && (apb_paddr_i <= 32'h3000_3FFF);
        sel_timer = (apb_paddr_i >= 32'h3000_4000) && (apb_paddr_i <= 32'h3000_4FFF);
        sel_plic  = (apb_paddr_i >= 32'h3000_5000) && (apb_paddr_i <= 32'h3000_5FFF);
        sel_clint = (apb_paddr_i >= 32'h3001_0000) && (apb_paddr_i <= 32'h3001_BFFF);
    end

    // ----------------------------------------------------------------
    // Per-peripheral APB response wires
    // ----------------------------------------------------------------
    // Flat peripherals (UART, SPI, I2C, Timer)
    logic [31:0] uart_prdata,  spi_prdata,  i2c_prdata,  timer_prdata;
    logic        uart_pready,  spi_pready,  i2c_pready,  timer_pready;
    logic        uart_pslverr, spi_pslverr, i2c_pslverr, timer_pslverr;

    // GPIO uses struct
    apb_req_t  gpio_req;
    apb_resp_t gpio_rsp;

    // PLIC and CLINT
    logic [31:0] plic_prdata,  clint_prdata;
    logic        plic_pready,  clint_pready;
    logic        plic_pslverr, clint_pslverr;

    // ----------------------------------------------------------------
    // Pack GPIO APB request struct
    // ----------------------------------------------------------------
    always_comb begin
        gpio_req.paddr   = apb_paddr_i;
        gpio_req.pwdata  = apb_pwdata_i;
        gpio_req.pwrite  = apb_pwrite_i;
        gpio_req.psel    = apb_psel_i & sel_gpio;
        gpio_req.penable = apb_penable_i;
        gpio_req.pstrb   = 4'hF;
        gpio_req.pprot   = '0;
    end

    // ----------------------------------------------------------------
    // Response mux — 7 peripherals
    // ----------------------------------------------------------------
    always_comb begin
        if (sel_uart) begin
            apb_prdata_o  = uart_prdata;
            apb_pready_o  = uart_pready;
            apb_pslverr_o = uart_pslverr;
        end else if (sel_gpio) begin
            apb_prdata_o  = gpio_rsp.prdata;
            apb_pready_o  = gpio_rsp.pready;
            apb_pslverr_o = gpio_rsp.pslverr;
        end else if (sel_spi) begin
            apb_prdata_o  = spi_prdata;
            apb_pready_o  = spi_pready;
            apb_pslverr_o = spi_pslverr;
        end else if (sel_i2c) begin
            apb_prdata_o  = i2c_prdata;
            apb_pready_o  = i2c_pready;
            apb_pslverr_o = i2c_pslverr;
        end else if (sel_timer) begin
            apb_prdata_o  = timer_prdata;
            apb_pready_o  = timer_pready;
            apb_pslverr_o = timer_pslverr;
        end else if (sel_plic) begin
            apb_prdata_o  = plic_prdata;
            apb_pready_o  = plic_pready;
            apb_pslverr_o = plic_pslverr;
        end else if (sel_clint) begin
            apb_prdata_o  = clint_prdata;
            apb_pready_o  = clint_pready;
            apb_pslverr_o = clint_pslverr;
        end else begin
            apb_prdata_o  = 32'h0;
            apb_pready_o  = 1'b1;   // No peripheral — return ready immediately
            apb_pslverr_o = 1'b0;
        end
    end

    // ----------------------------------------------------------------
    // Internal interrupt signals — collected for PLIC intr_src_i
    // ----------------------------------------------------------------
    logic        uart_irq;
    logic        gpio_irq;
    logic [1:0]  spi_irq;
    logic        i2c_irq;
    logic [3:0]  timer_irq;

    // Interrupt source mapping (source 0 reserved per PLIC spec)
    logic [31:0] intr_src;
    always_comb begin
        intr_src        = '0;
        intr_src[0]     = 1'b0;          // Reserved
        intr_src[1]     = uart_irq;      // UART
        intr_src[2]     = gpio_irq;      // GPIO
        intr_src[3]     = spi_irq[0];    // SPI event 0
        intr_src[4]     = spi_irq[1];    // SPI event 1
        intr_src[5]     = i2c_irq;       // I2C
        intr_src[6]     = timer_irq[0];  // Timer0 overflow
        intr_src[7]     = timer_irq[1];  // Timer0 compare
        intr_src[8]     = timer_irq[2];  // Timer1 overflow
        intr_src[9]     = timer_irq[3];  // Timer1 compare
        // [31:10] = 0 (unused sources)
    end

    // ----------------------------------------------------------------
    // UART
    // ----------------------------------------------------------------
    apb_uart uart_i (
        .CLK     (clk_i),
        .RSTN    (rst_ni),
        .PADDR   (apb_paddr_i[4:2]),
        .PWDATA  (apb_pwdata_i),
        .PWRITE  (apb_pwrite_i),
        .PSEL    (apb_psel_i & sel_uart),
        .PENABLE (apb_penable_i),
        .PRDATA  (uart_prdata),
        .PREADY  (uart_pready),
        .PSLVERR (uart_pslverr),
        .SIN     (uart_rx_i),
        .SOUT    (uart_tx_o),
        .INT     (uart_irq),
        .CTSN    (1'b1),
        .DSRN    (1'b1),
        .DCDN    (1'b1),
        .RIN     (1'b1),
        .RTSN    (),
        .DTRN    (),
        .OUT1N   (),
        .OUT2N   ()
    );

    // ----------------------------------------------------------------
    // GPIO — direct struct connection (SV, no shim needed)
    // ----------------------------------------------------------------
    logic [31:0] gpio_in_sync_nc;   // Not connected — internal sync output
    logic [31:0] gpio_pin_irq_nc;   // Not connected — use global_interrupt_o

    gpio_apb_wrap #(
        .ADDR_WIDTH (32),
        .DATA_WIDTH (32),
        .apb_req_t  (apb_req_t),
        .apb_rsp_t  (apb_resp_t)
    ) gpio_i (
        .clk_i,
        .rst_ni,
        .gpio_in                (gpio_in_i),
        .gpio_out               (gpio_out_o),
        .gpio_tx_en_o           (gpio_tx_en_o),
        .gpio_in_sync_o         (gpio_in_sync_nc),
        .global_interrupt_o     (gpio_irq),
        .pin_level_interrupts_o (gpio_pin_irq_nc),
        .apb_req_i              (gpio_req),
        .apb_rsp_o              (gpio_rsp)
    );

    // ----------------------------------------------------------------
    // SPI Master — external flash
    // ----------------------------------------------------------------
    logic [1:0] spi_mode_nc;

    apb_spi_master #(
        .APB_ADDR_WIDTH (12)
    ) spi_i (
        .HCLK     (clk_i),
        .HRESETn  (rst_ni),
        .PADDR    (apb_paddr_i[11:0]),
        .PWDATA   (apb_pwdata_i),
        .PWRITE   (apb_pwrite_i),
        .PSEL     (apb_psel_i & sel_spi),
        .PENABLE  (apb_penable_i),
        .PRDATA   (spi_prdata),
        .PREADY   (spi_pready),
        .PSLVERR  (spi_pslverr),
        .events_o (spi_irq),
        .spi_clk  (spi_clk_o),
        .spi_csn0 (spi_csn0_o),
        .spi_csn1 (),
        .spi_csn2 (),
        .spi_csn3 (),
        .spi_mode (spi_mode_nc),
        .spi_sdo0 (spi_sdo0_o),
        .spi_sdo1 (),
        .spi_sdo2 (),
        .spi_sdo3 (),
        .spi_sdi0 (spi_sdi0_i),
        .spi_sdi1 (1'b0),
        .spi_sdi2 (1'b0),
        .spi_sdi3 (1'b0)
    );

    // ----------------------------------------------------------------
    // I2C — separate pad signals (ASIC safe, no inout)
    // ----------------------------------------------------------------
    apb_i2c #(
        .APB_ADDR_WIDTH (12)
    ) i2c_i (
        .HCLK         (clk_i),
        .HRESETn      (rst_ni),
        .PADDR        (apb_paddr_i[11:0]),
        .PWDATA       (apb_pwdata_i),
        .PWRITE       (apb_pwrite_i),
        .PSEL         (apb_psel_i & sel_i2c),
        .PENABLE      (apb_penable_i),
        .PRDATA       (i2c_prdata),
        .PREADY       (i2c_pready),
        .PSLVERR      (i2c_pslverr),
        .interrupt_o  (i2c_irq),
        .scl_pad_i    (i2c_scl_i),
        .scl_pad_o    (i2c_scl_o),
        .scl_padoen_o (i2c_scl_oe_o),
        .sda_pad_i    (i2c_sda_i),
        .sda_pad_o    (i2c_sda_o),
        .sda_padoen_o (i2c_sda_oe_o)
    );

    // ----------------------------------------------------------------
    // Timer — 2 timers, irq_o[3:0]
    // ----------------------------------------------------------------
    apb_timer #(
        .APB_ADDR_WIDTH (12),
        .TIMER_CNT      (2)
    ) timer_i (
        .HCLK    (clk_i),
        .HRESETn (rst_ni),
        .PADDR   (apb_paddr_i[11:0]),
        .PWDATA  (apb_pwdata_i),
        .PWRITE  (apb_pwrite_i),
        .PSEL    (apb_psel_i & sel_timer),
        .PENABLE (apb_penable_i),
        .PRDATA  (timer_prdata),
        .PREADY  (timer_pready),
        .PSLVERR (timer_pslverr),
        .irq_o   (timer_irq)
    );

    // ----------------------------------------------------------------
    // PLIC — collects all peripheral IRQs, sends single IRQ to core
    // ----------------------------------------------------------------
    plic_apb_wrap #(
        .N_SOURCE (32),
        .N_TARGET (1),
        .MAX_PRIO (7)
    ) plic_i (
        .clk_i,
        .rst_ni,
        .paddr_i    (apb_paddr_i),
        .pwdata_i   (apb_pwdata_i),
        .pwrite_i   (apb_pwrite_i),
        .psel_i     (apb_psel_i & sel_plic),
        .penable_i  (apb_penable_i),
        .prdata_o   (plic_prdata),
        .pready_o   (plic_pready),
        .pslverr_o  (plic_pslverr),
        .intr_src_i (intr_src),
        .irq_o      (plic_irq_o),
        .irq_id_o   (plic_irq_id_o)
    );

    // ----------------------------------------------------------------
    // CLINT — timer and software interrupts for core
    // ----------------------------------------------------------------
    clint_apb_wrap clint_i (
        .clk_i,
        .rst_ni,
        .testmode_i,
        .rtc_i,
        .paddr_i    (apb_paddr_i),
        .pwdata_i   (apb_pwdata_i),
        .pwrite_i   (apb_pwrite_i),
        .psel_i     (apb_psel_i & sel_clint),
        .penable_i  (apb_penable_i),
        .prdata_o   (clint_prdata),
        .pready_o   (clint_pready),
        .pslverr_o  (clint_pslverr),
        .timer_irq_o (clint_timer_irq_o),
        .ipi_o       (clint_ipi_o)
    );

endmodule
