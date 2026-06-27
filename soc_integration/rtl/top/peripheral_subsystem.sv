`include "apb/typedef.svh"
`include "apb/assign.svh"
`include "soc_defines.vh"

// =====================================================================
// peripheral_subsystem
// ---------------------------------------------------------------------
// AXI-Lite-to-APB fanout for M_Square-SoC peripherals:
//   UART, GPIO, SPI, I2C, Timer(s), PLIC, CLINT
//
// All bus/peripheral widths are parameterized. Defaults match the
// originally verified configuration (Level 1/2/3 tests pass unmodified
// with default parameters).
// =====================================================================

module peripheral_subsystem
    import apb_pkg::*;
#(
    parameter int ADDR_WIDTH = 32,            // APB address bus width
    parameter int DATA_WIDTH = 32,            // APB data bus width
    parameter int GPIO_WIDTH = 32,            // Number of GPIO pins
    parameter int TIMER_CNT  = 2,             // Number of timer instances
    parameter int N_SOURCE   = 32,            // PLIC interrupt sources
    parameter int N_TARGET   = 1,             // PLIC targets (harts)
    parameter int MAX_PRIO   = 7,             // PLIC max priority level
    parameter int STRB_WIDTH = DATA_WIDTH/8   // APB write-strobe width
)
(
    input  logic                            clk_i,
    input  logic                            rst_ni,
    input  logic                            testmode_i,  // CLINT scan-test enable
    input  logic                            rtc_i,       // CLINT 32.768 kHz RTC tick

    // ── Flat APB slave port — from AXI-Lite to APB bridge ──────────────
    input  logic [ADDR_WIDTH-1:0]           apb_paddr_i,
    input  logic [DATA_WIDTH-1:0]           apb_pwdata_i,
    input  logic                            apb_pwrite_i,
    input  logic                            apb_psel_i,
    input  logic                            apb_penable_i,
    output logic [DATA_WIDTH-1:0]           apb_prdata_o,
    output logic                            apb_pready_o,
    output logic                            apb_pslverr_o,

    // ── UART ─────────────────────────────────────────────────────────
    input  logic                            uart_rx_i,
    output logic                            uart_tx_o,

    // ── GPIO ─────────────────────────────────────────────────────────
    input  logic [GPIO_WIDTH-1:0]           gpio_in_i,
    output logic [GPIO_WIDTH-1:0]           gpio_out_o,
    output logic [GPIO_WIDTH-1:0]           gpio_tx_en_o,

    // ── SPI ──────────────────────────────────────────────────────────
    output logic                            spi_clk_o,
    output logic                            spi_csn0_o,
    output logic                            spi_sdo0_o,
    input  logic                            spi_sdi0_i,

    // ── I2C ──────────────────────────────────────────────────────────
    input  logic                            i2c_scl_i,
    output logic                            i2c_scl_o,
    output logic                            i2c_scl_oe_o,
    input  logic                            i2c_sda_i,
    output logic                            i2c_sda_o,
    output logic                            i2c_sda_oe_o,

    // ── PLIC ─────────────────────────────────────────────────────────
    output logic                            plic_irq_o,
    output logic [$clog2(N_SOURCE+1)-1:0]   plic_irq_id_o,

    // ── CLINT ────────────────────────────────────────────────────────
    output logic [1:0]                      clint_timer_irq_o,
    output logic [1:0]                      clint_ipi_o
);

    // ----------------------------------------------------------------
    // Elaboration-time sanity check (simulation only — no synthesis
    // impact; `ifndef SYNTHESIS guards it out of synthesis runs)
    // ----------------------------------------------------------------
`ifndef SYNTHESIS
    initial begin
        if ((6 + (TIMER_CNT*2)) > N_SOURCE) begin
            $fatal(1,
                "peripheral_subsystem: TIMER_CNT=%0d requires %0d PLIC sources but N_SOURCE=%0d",
                TIMER_CNT, 6 + (TIMER_CNT*2), N_SOURCE);
        end
    end
`endif

    // ----------------------------------------------------------------
    // APB typedef — for GPIO struct port
    // ----------------------------------------------------------------
    `APB_TYPEDEF_ALL(apb, logic [ADDR_WIDTH-1:0], logic [DATA_WIDTH-1:0], logic [STRB_WIDTH-1:0])

    // ----------------------------------------------------------------
    // Address decode — using soc_defines.vh
    // ----------------------------------------------------------------
    logic sel_uart, sel_gpio, sel_spi, sel_i2c, sel_timer, sel_plic, sel_clint;

    always_comb begin
        sel_uart  = (apb_paddr_i >= `UART_START_ADDR)  && (apb_paddr_i <= `UART_END_ADDR);
        sel_gpio  = (apb_paddr_i >= `GPIO_START_ADDR)  && (apb_paddr_i <= `GPIO_END_ADDR);
        sel_spi   = (apb_paddr_i >= `SPI_START_ADDR)   && (apb_paddr_i <= `SPI_END_ADDR);
        sel_i2c   = (apb_paddr_i >= `I2C_START_ADDR)   && (apb_paddr_i <= `I2C_END_ADDR);
        sel_timer = (apb_paddr_i >= `TIMER_START_ADDR) && (apb_paddr_i <= `TIMER_END_ADDR);
        sel_plic  = (apb_paddr_i >= `PLIC_START_ADDR)  && (apb_paddr_i <= `PLIC_END_ADDR);
        sel_clint = (apb_paddr_i >= `CLINT_START_ADDR) && (apb_paddr_i <= `CLINT_END_ADDR);
    end

    // ----------------------------------------------------------------
    // Per-peripheral APB response wires
    // ----------------------------------------------------------------
    logic [DATA_WIDTH-1:0] uart_prdata,  spi_prdata,  i2c_prdata,  timer_prdata;
    logic                  uart_pready,  spi_pready,  i2c_pready,  timer_pready;
    logic                  uart_pslverr, spi_pslverr, i2c_pslverr, timer_pslverr;

    apb_req_t  gpio_req;
    apb_resp_t gpio_rsp;

    logic [DATA_WIDTH-1:0] plic_prdata,  clint_prdata;
    logic                  plic_pready,  clint_pready;
    logic                  plic_pslverr, clint_pslverr;

    // ----------------------------------------------------------------
    // Pack GPIO APB request struct
    // ----------------------------------------------------------------
    always_comb begin
        gpio_req.paddr   = apb_paddr_i;
        gpio_req.pwdata  = apb_pwdata_i;
        gpio_req.pwrite  = apb_pwrite_i;
        gpio_req.psel    = apb_psel_i & sel_gpio;
        gpio_req.penable = apb_penable_i;
        gpio_req.pstrb   = '1;   // all byte lanes active (width = STRB_WIDTH)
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
            apb_prdata_o  = '0;
            apb_pready_o  = 1'b1;   // no peripheral selected — don't hang the bus
            apb_pslverr_o = 1'b0;
        end
    end

    // ----------------------------------------------------------------
    // Interrupt signals
    // ----------------------------------------------------------------
    logic                      uart_irq;
    logic                      gpio_irq;
    logic [1:0]                spi_irq;
    logic                      i2c_irq;
    logic [(TIMER_CNT*2)-1:0]  timer_irq;

    logic [N_SOURCE-1:0] intr_src;

    always_comb begin
        intr_src    = '0;
        intr_src[0] = 1'b0;       // Reserved per PLIC spec (0 = no interrupt)
        intr_src[1] = uart_irq;
        intr_src[2] = gpio_irq;
        intr_src[3] = spi_irq[0];
        intr_src[4] = spi_irq[1];
        intr_src[5] = i2c_irq;

        // Timer interrupt sources — 2 events (overflow, compare) per timer
        // instance, generic over TIMER_CNT. Range checked at elaboration
        // by the $fatal guard above.
        for (int t = 0; t < TIMER_CNT; t++) begin
            intr_src[6 + (t*2)]     = timer_irq[(t*2)];     // overflow
            intr_src[6 + (t*2) + 1] = timer_irq[(t*2) + 1]; // compare
        end
        // Remaining bits up to N_SOURCE-1 stay 0 (reserved for future use)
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
    // GPIO
    // ----------------------------------------------------------------
    logic [GPIO_WIDTH-1:0] gpio_in_sync_nc;
    logic [GPIO_WIDTH-1:0] gpio_pin_irq_nc;

    gpio_apb_wrap #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH),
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
    // SPI Master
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
    // I2C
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
    // Timer
    // ----------------------------------------------------------------
    apb_timer #(
        .APB_ADDR_WIDTH (12),
        .TIMER_CNT      (TIMER_CNT)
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
    // PLIC
    // ----------------------------------------------------------------
    plic_apb_wrap #(
        .N_SOURCE (N_SOURCE),
        .N_TARGET (N_TARGET),
        .MAX_PRIO (MAX_PRIO)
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
    // CLINT
    // ----------------------------------------------------------------
    clint_apb_wrap clint_i (
        .clk_i,
        .rst_ni,
        .testmode_i,
        .rtc_i,
        .paddr_i     (apb_paddr_i),
        .pwdata_i    (apb_pwdata_i),
        .pwrite_i    (apb_pwrite_i),
        .psel_i      (apb_psel_i & sel_clint),
        .penable_i   (apb_penable_i),
        .prdata_o    (clint_prdata),
        .pready_o    (clint_pready),
        .pslverr_o   (clint_pslverr),
        .timer_irq_o (clint_timer_irq_o),
        .ipi_o       (clint_ipi_o)
    );

endmodule
