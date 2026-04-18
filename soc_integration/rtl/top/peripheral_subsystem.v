`include "soc_defines.vh"

module peripheral_subsystem (
    input  wire        clk_i,
    input  wire        rst_ni,

    // Flat APB slave port — from AXI-Lite to APB bridge
    input  wire [31:0] apb_paddr,
    input  wire [31:0] apb_pwdata,
    input  wire        apb_pwrite,
    input  wire        apb_psel,
    input  wire        apb_penable,
    output wire [31:0] apb_prdata,
    output wire        apb_pready,
    output wire        apb_pslverr,

    // UART — fingerprint sensor
    input  wire        uart_rx_i,
    output wire        uart_tx_o,
    output wire        uart_irq_o,

    // GPIO
    input  wire [31:0] gpio_in_i,
    output wire [31:0] gpio_out_o,
    output wire [31:0] gpio_tx_en_o,
    output wire        gpio_irq_o,

    // SPI — external flash
    output wire        spi_clk_o,
    output wire        spi_csn0_o,
    output wire        spi_sdo0_o,
    input  wire        spi_sdi0_i,
    output wire [1:0]  spi_irq_o,

    // I2C
    input  wire        i2c_scl_i,
    output wire        i2c_scl_o,
    output wire        i2c_scl_oe_o,
    input  wire        i2c_sda_i,
    output wire        i2c_sda_o,
    output wire        i2c_sda_oe_o,
    output wire        i2c_irq_o,

    // Timer — 2 timers x 2 interrupts = 4
    output wire [3:0]  timer_irq_o
);

    // ----------------------------------------------------------------
    // Address decode
    // ----------------------------------------------------------------
    wire sel_uart  = (apb_paddr >= `UART_START_ADDR)  && (apb_paddr <= `UART_END_ADDR);
    wire sel_gpio  = (apb_paddr >= `GPIO_START_ADDR)  && (apb_paddr <= `GPIO_END_ADDR);
    wire sel_spi   = (apb_paddr >= `SPI_START_ADDR)   && (apb_paddr <= `SPI_END_ADDR);
    wire sel_i2c   = (apb_paddr >= `I2C_START_ADDR)   && (apb_paddr <= `I2C_END_ADDR);
    wire sel_timer = (apb_paddr >= `TIMER_START_ADDR) && (apb_paddr <= `TIMER_END_ADDR);

    // ----------------------------------------------------------------
    // Per-peripheral response wires
    // ----------------------------------------------------------------
    wire [31:0] uart_prdata,  gpio_prdata,  spi_prdata,  i2c_prdata,  timer_prdata;
    wire        uart_pready,  gpio_pready,  spi_pready,  i2c_pready,  timer_pready;
    wire        uart_pslverr, gpio_pslverr, spi_pslverr, i2c_pslverr, timer_pslverr;

    // ----------------------------------------------------------------
    // Response mux
    // ----------------------------------------------------------------
    assign apb_prdata  = sel_uart  ? uart_prdata   :
                         sel_gpio  ? gpio_prdata   :
                         sel_spi   ? spi_prdata    :
                         sel_i2c   ? i2c_prdata    :
                         sel_timer ? timer_prdata  : 32'h0;

    assign apb_pready  = sel_uart  ? uart_pready   :
                         sel_gpio  ? gpio_pready   :
                         sel_spi   ? spi_pready    :
                         sel_i2c   ? i2c_pready    :
                         sel_timer ? timer_pready  : 1'b1;

    assign apb_pslverr = sel_uart  ? uart_pslverr  :
                         sel_gpio  ? gpio_pslverr  :
                         sel_spi   ? spi_pslverr   :
                         sel_i2c   ? i2c_pslverr   :
                         sel_timer ? timer_pslverr : 1'b0;

    // ----------------------------------------------------------------
    // UART
    // ----------------------------------------------------------------
    apb_uart uart_i (
        .CLK     (clk_i),
        .RSTN    (rst_ni),
        .PADDR   (apb_paddr[4:2]),
        .PWDATA  (apb_pwdata),
        .PWRITE  (apb_pwrite),
        .PSEL    (apb_psel & sel_uart),
        .PENABLE (apb_penable),
        .PRDATA  (uart_prdata),
        .PREADY  (uart_pready),
        .PSLVERR (uart_pslverr),
        .SIN     (uart_rx_i),
        .SOUT    (uart_tx_o),
        .INT     (uart_irq_o),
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
    // GPIO — via SV shim gpio_apb_flat
    // ----------------------------------------------------------------
    wire [31:0] gpio_in_sync_unused;
    wire [31:0] gpio_pin_irq_unused;

    gpio_apb_flat #(
        .ADDR_WIDTH (32),
        .DATA_WIDTH (32)
    ) gpio_i (
        .clk_i          (clk_i),
        .rst_ni         (rst_ni),
        .paddr_i        (apb_paddr),
        .pwdata_i       (apb_pwdata),
        .pwrite_i       (apb_pwrite),
        .psel_i         (apb_psel & sel_gpio),
        .penable_i      (apb_penable),
        .prdata_o       (gpio_prdata),
        .pready_o       (gpio_pready),
        .pslverr_o      (gpio_pslverr),
        .gpio_in_i      (gpio_in_i),
        .gpio_out_o     (gpio_out_o),
        .gpio_tx_en_o   (gpio_tx_en_o),
        .gpio_in_sync_o (gpio_in_sync_unused),
        .global_irq_o   (gpio_irq_o),
        .pin_irq_o      (gpio_pin_irq_unused)
    );

    // ----------------------------------------------------------------
    // SPI Master
    // ----------------------------------------------------------------
    wire [1:0] spi_mode_unused;

    apb_spi_master #(
        .APB_ADDR_WIDTH (12)
    ) spi_i (
        .HCLK     (clk_i),
        .HRESETn  (rst_ni),
        .PADDR    (apb_paddr[11:0]),
        .PWDATA   (apb_pwdata),
        .PWRITE   (apb_pwrite),
        .PSEL     (apb_psel & sel_spi),
        .PENABLE  (apb_penable),
        .PRDATA   (spi_prdata),
        .PREADY   (spi_pready),
        .PSLVERR  (spi_pslverr),
        .events_o (spi_irq_o),
        .spi_clk  (spi_clk_o),
        .spi_csn0 (spi_csn0_o),
        .spi_csn1 (),
        .spi_csn2 (),
        .spi_csn3 (),
        .spi_mode (spi_mode_unused),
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
        .PADDR        (apb_paddr[11:0]),
        .PWDATA       (apb_pwdata),
        .PWRITE       (apb_pwrite),
        .PSEL         (apb_psel & sel_i2c),
        .PENABLE      (apb_penable),
        .PRDATA       (i2c_prdata),
        .PREADY       (i2c_pready),
        .PSLVERR      (i2c_pslverr),
        .interrupt_o  (i2c_irq_o),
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
        .TIMER_CNT      (2)
    ) timer_i (
        .HCLK    (clk_i),
        .HRESETn (rst_ni),
        .PADDR   (apb_paddr[11:0]),
        .PWDATA  (apb_pwdata),
        .PWRITE  (apb_pwrite),
        .PSEL    (apb_psel & sel_timer),
        .PENABLE (apb_penable),
        .PRDATA  (timer_prdata),
        .PREADY  (timer_pready),
        .PSLVERR (timer_pslverr),
        .irq_o   (timer_irq_o)
    );

endmodule
