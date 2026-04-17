// soc_nocore.v
// SoC top-level without RISC-V core — for UVM peripheral verification
// AXI-Lite VIP drives the slave port
// Simple AXI-Lite to APB bridge — state machine (plain Verilog)

`include "soc_defines.vh"

module soc_nocore (
    input  wire        clk_i,
    input  wire        rst_ni,

    // -------------------------------------------------------
    // AXI-Lite Slave port — VIP connects here
    // -------------------------------------------------------
    // Write address channel
    input  wire [31:0] s_axi_awaddr,
    input  wire [2:0]  s_axi_awprot,
    input  wire        s_axi_awvalid,
    output wire        s_axi_awready,
    // Write data channel
    input  wire [31:0] s_axi_wdata,
    input  wire [3:0]  s_axi_wstrb,
    input  wire        s_axi_wvalid,
    output wire        s_axi_wready,
    // Write response channel
    output wire [1:0]  s_axi_bresp,
    output wire        s_axi_bvalid,
    input  wire        s_axi_bready,
    // Read address channel
    input  wire [31:0] s_axi_araddr,
    input  wire [2:0]  s_axi_arprot,
    input  wire        s_axi_arvalid,
    output wire        s_axi_arready,
    // Read data channel
    output wire [31:0] s_axi_rdata,
    output wire [1:0]  s_axi_rresp,
    output wire        s_axi_rvalid,
    input  wire        s_axi_rready,

    // -------------------------------------------------------
    // Peripheral pins
    // -------------------------------------------------------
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

    // Timer
    output wire [3:0]  timer_irq_o
);

    // -------------------------------------------------------
    // Internal APB wires — connect bridge to peripheral_subsystem
    // -------------------------------------------------------
    reg  [31:0] apb_paddr_r;
    reg  [31:0] apb_pwdata_r;
    reg         apb_pwrite_r;
    reg         apb_psel_r;
    reg         apb_penable_r;
    wire [31:0] apb_prdata;
    wire        apb_pready;
    wire        apb_pslverr;

    // -------------------------------------------------------
    // AXI-Lite input capture registers
    // -------------------------------------------------------
    reg  [31:0] aw_addr_r;
    reg         aw_captured;
    reg  [31:0] w_data_r;
    reg  [3:0]  w_strb_r;
    reg         w_captured;
    reg  [31:0] ar_addr_r;
    reg         ar_captured;

    // -------------------------------------------------------
    // AXI-Lite output registers
    // -------------------------------------------------------
    reg        aw_ready_r;
    reg        w_ready_r;
    reg        ar_ready_r;
    reg        b_valid_r;
    reg [1:0]  b_resp_r;
    reg        r_valid_r;
    reg [31:0] r_data_r;
    reg [1:0]  r_resp_r;

    assign s_axi_awready = aw_ready_r;
    assign s_axi_wready  = w_ready_r;
    assign s_axi_arready = ar_ready_r;
    assign s_axi_bvalid  = b_valid_r;
    assign s_axi_bresp   = b_resp_r;
    assign s_axi_rvalid  = r_valid_r;
    assign s_axi_rdata   = r_data_r;
    assign s_axi_rresp   = r_resp_r;

    // -------------------------------------------------------
    // AXI-Lite to APB bridge — state machine
    // -------------------------------------------------------
    // States
    localparam [2:0] IDLE       = 3'd0;
    localparam [2:0] APB_SETUP  = 3'd1;
    localparam [2:0] APB_ENABLE = 3'd2;

    reg [2:0] state;
    reg       is_write;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            state          <= IDLE;
            apb_psel_r     <= 1'b0;
            apb_penable_r  <= 1'b0;
            apb_pwrite_r   <= 1'b0;
            apb_paddr_r    <= 32'h0;
            apb_pwdata_r   <= 32'h0;
            aw_ready_r     <= 1'b0;
            w_ready_r      <= 1'b0;
            ar_ready_r     <= 1'b0;
            b_valid_r      <= 1'b0;
            b_resp_r       <= 2'b00;
            r_valid_r      <= 1'b0;
            r_data_r       <= 32'h0;
            r_resp_r       <= 2'b00;
            aw_captured    <= 1'b0;
            w_captured     <= 1'b0;
            ar_captured    <= 1'b0;
            is_write       <= 1'b0;
        end else begin

            // Default — deassert ready pulses
            aw_ready_r <= 1'b0;
            w_ready_r  <= 1'b0;
            ar_ready_r <= 1'b0;

            // Clear B response once acknowledged
            if (b_valid_r && s_axi_bready)
                b_valid_r <= 1'b0;

            // Clear R response once acknowledged
            if (r_valid_r && s_axi_rready)
                r_valid_r <= 1'b0;

            case (state)

                // --------------------------------------------------
                IDLE: begin
                    apb_psel_r    <= 1'b0;
                    apb_penable_r <= 1'b0;

                    // Capture write address
                    if (s_axi_awvalid && !aw_captured) begin
                        aw_addr_r   <= s_axi_awaddr;
                        aw_captured <= 1'b1;
                        aw_ready_r  <= 1'b1;
                    end

                    // Capture write data
                    if (s_axi_wvalid && !w_captured) begin
                        w_data_r   <= s_axi_wdata;
                        w_strb_r   <= s_axi_wstrb;
                        w_captured <= 1'b1;
                        w_ready_r  <= 1'b1;
                    end

                    // Capture read address
                    // Only accept read if no pending write
                    if (s_axi_arvalid && !ar_captured && !aw_captured) begin
                        ar_addr_r   <= s_axi_araddr;
                        ar_captured <= 1'b1;
                        ar_ready_r  <= 1'b1;
                    end

                    // Start write APB transaction
                    // Both AW and W must be captured, and B channel must be free
                    if (aw_captured && w_captured && !b_valid_r) begin
                        apb_paddr_r  <= aw_addr_r;
                        apb_pwdata_r <= w_data_r;
                        apb_pwrite_r <= 1'b1;
                        apb_psel_r   <= 1'b1;
                        apb_penable_r<= 1'b0;
                        is_write     <= 1'b1;
                        aw_captured  <= 1'b0;
                        w_captured   <= 1'b0;
                        state        <= APB_SETUP;
                    end
                    // Start read APB transaction
                    // R channel must be free
                    else if (ar_captured && !r_valid_r) begin
                        apb_paddr_r  <= ar_addr_r;
                        apb_pwdata_r <= 32'h0;
                        apb_pwrite_r <= 1'b0;
                        apb_psel_r   <= 1'b1;
                        apb_penable_r<= 1'b0;
                        is_write     <= 1'b0;
                        ar_captured  <= 1'b0;
                        state        <= APB_SETUP;
                    end
                end

                // --------------------------------------------------
                // APB setup phase — PSEL=1, PENABLE=0
                APB_SETUP: begin
                    apb_penable_r <= 1'b1;
                    state         <= APB_ENABLE;
                end

                // --------------------------------------------------
                // APB enable phase — PSEL=1, PENABLE=1, wait for PREADY
                APB_ENABLE: begin
                    if (apb_pready) begin
                        apb_psel_r    <= 1'b0;
                        apb_penable_r <= 1'b0;

                        if (is_write) begin
                            // Write response to AXI-Lite
                            b_valid_r <= 1'b1;
                            b_resp_r  <= apb_pslverr ? 2'b10 : 2'b00;
                        end else begin
                            // Read response to AXI-Lite
                            r_valid_r <= 1'b1;
                            r_data_r  <= apb_prdata;
                            r_resp_r  <= apb_pslverr ? 2'b10 : 2'b00;
                        end

                        state <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

    // -------------------------------------------------------
    // Peripheral subsystem — all 5 peripherals
    // -------------------------------------------------------
    peripheral_subsystem periph_i (
        .clk_i        (clk_i),
        .rst_ni       (rst_ni),
        // APB bus
        .apb_paddr    (apb_paddr_r),
        .apb_pwdata   (apb_pwdata_r),
        .apb_pwrite   (apb_pwrite_r),
        .apb_psel     (apb_psel_r),
        .apb_penable  (apb_penable_r),
        .apb_prdata   (apb_prdata),
        .apb_pready   (apb_pready),
        .apb_pslverr  (apb_pslverr),
        // UART
        .uart_rx_i    (uart_rx_i),
        .uart_tx_o    (uart_tx_o),
        .uart_irq_o   (uart_irq_o),
        // GPIO
        .gpio_in_i    (gpio_in_i),
        .gpio_out_o   (gpio_out_o),
        .gpio_tx_en_o (gpio_tx_en_o),
        .gpio_irq_o   (gpio_irq_o),
        // SPI
        .spi_clk_o    (spi_clk_o),
        .spi_csn0_o   (spi_csn0_o),
        .spi_sdo0_o   (spi_sdo0_o),
        .spi_sdi0_i   (spi_sdi0_i),
        .spi_irq_o    (spi_irq_o),
        // I2C
        .i2c_scl_i    (i2c_scl_i),
        .i2c_scl_o    (i2c_scl_o),
        .i2c_scl_oe_o (i2c_scl_oe_o),
        .i2c_sda_i    (i2c_sda_i),
        .i2c_sda_o    (i2c_sda_o),
        .i2c_sda_oe_o (i2c_sda_oe_o),
        .i2c_irq_o    (i2c_irq_o),
        // Timer
        .timer_irq_o  (timer_irq_o)
    );

endmodule
