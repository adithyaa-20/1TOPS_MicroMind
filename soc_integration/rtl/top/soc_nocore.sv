// soc_nocore.sv
// SoC top-level without RISC-V core — for UVM peripheral verification
// AXI-Lite VIP drives the slave port
// Built-in AXI-Lite to APB bridge state machine (plain SV, no external IP)
// All 7 peripherals connected: UART, GPIO, SPI, I2C, TIMER, PLIC, CLINT

`include "soc_defines.vh"

module soc_nocore (
    input  logic        clk_i,
    input  logic        rst_ni,
    input  logic        testmode_i,    // Passed to CLINT
    input  logic        rtc_i,         // Real-time clock for CLINT (32.768 kHz)

    // ─────────────────────────────────────────────────────────────────
    // AXI-Lite Slave port — UVM VIP connects here
    // ─────────────────────────────────────────────────────────────────
    // Write address channel
    input  logic [31:0] s_axi_awaddr,
    input  logic [2:0]  s_axi_awprot,
    input  logic        s_axi_awvalid,
    output logic        s_axi_awready,
    // Write data channel
    input  logic [31:0] s_axi_wdata,
    input  logic [3:0]  s_axi_wstrb,
    input  logic        s_axi_wvalid,
    output logic        s_axi_wready,
    // Write response channel
    output logic [1:0]  s_axi_bresp,
    output logic        s_axi_bvalid,
    input  logic        s_axi_bready,
    // Read address channel
    input  logic [31:0] s_axi_araddr,
    input  logic [2:0]  s_axi_arprot,
    input  logic        s_axi_arvalid,
    output logic        s_axi_arready,
    // Read data channel
    output logic [31:0] s_axi_rdata,
    output logic [1:0]  s_axi_rresp,
    output logic        s_axi_rvalid,
    input  logic        s_axi_rready,

    // ─────────────────────────────────────────────────────────────────
    // Peripheral pins
    // ─────────────────────────────────────────────────────────────────
    // UART
    input  logic        uart_rx_i,
    output logic        uart_tx_o,

    // GPIO
    input  logic [31:0] gpio_in_i,
    output logic [31:0] gpio_out_o,
    output logic [31:0] gpio_tx_en_o,

    // SPI
    output logic        spi_clk_o,
    output logic        spi_csn0_o,
    output logic        spi_sdo0_o,
    input  logic        spi_sdi0_i,

    // I2C
    input  logic        i2c_scl_i,
    output logic        i2c_scl_o,
    output logic        i2c_scl_oe_o,
    input  logic        i2c_sda_i,
    output logic        i2c_sda_o,
    output logic        i2c_sda_oe_o,

    // ─────────────────────────────────────────────────────────────────
    // Interrupt outputs — to core (observed by VIP in nocore mode)
    // ─────────────────────────────────────────────────────────────────
    output logic        plic_irq_o,        // PLIC → core external interrupt
    output logic [5:0]  plic_irq_id_o,     // PLIC interrupt source ID
    output logic [1:0]  clint_timer_irq_o, // CLINT timer interrupt (mtip)
    output logic [1:0]  clint_ipi_o        // CLINT software interrupt (msip)
);

    // ----------------------------------------------------------------
    // Internal APB wires — bridge output to peripheral_subsystem input
    // ----------------------------------------------------------------
    logic [31:0] apb_paddr;
    logic [31:0] apb_pwdata;
    logic        apb_pwrite;
    logic        apb_psel;
    logic        apb_penable;
    logic [31:0] apb_prdata;
    logic        apb_pready;
    logic        apb_pslverr;

    // ----------------------------------------------------------------
    // AXI-Lite capture registers
    // ----------------------------------------------------------------
    logic [31:0] aw_addr_r;
    logic        aw_captured;
    logic [31:0] w_data_r;
    logic [3:0]  w_strb_r;
    logic        w_captured;
    logic [31:0] ar_addr_r;
    logic        ar_captured;

    // ----------------------------------------------------------------
    // AXI-Lite output registers
    // ----------------------------------------------------------------
    logic        aw_ready_r, w_ready_r, ar_ready_r;
    logic        b_valid_r;
    logic [1:0]  b_resp_r;
    logic        r_valid_r;
    logic [31:0] r_data_r;
    logic [1:0]  r_resp_r;

    assign s_axi_awready = aw_ready_r;
    assign s_axi_wready  = w_ready_r;
    assign s_axi_arready = ar_ready_r;
    assign s_axi_bvalid  = b_valid_r;
    assign s_axi_bresp   = b_resp_r;
    assign s_axi_rvalid  = r_valid_r;
    assign s_axi_rdata   = r_data_r;
    assign s_axi_rresp   = r_resp_r;

    // ----------------------------------------------------------------
    // AXI-Lite to APB bridge state machine
    // ----------------------------------------------------------------
    typedef enum logic [1:0] {
        IDLE       = 2'd0,
        APB_SETUP  = 2'd1,
        APB_ENABLE = 2'd2
    } bridge_state_t;

    bridge_state_t state;
    logic          is_write;

    logic [31:0] apb_paddr_r;
    logic [31:0] apb_pwdata_r;
    logic        apb_pwrite_r;
    logic        apb_psel_r;
    logic        apb_penable_r;

    assign apb_paddr   = apb_paddr_r;
    assign apb_pwdata  = apb_pwdata_r;
    assign apb_pwrite  = apb_pwrite_r;
    assign apb_psel    = apb_psel_r;
    assign apb_penable = apb_penable_r;

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            state          <= IDLE;
            apb_psel_r     <= 1'b0;
            apb_penable_r  <= 1'b0;
            apb_pwrite_r   <= 1'b0;
            apb_paddr_r    <= '0;
            apb_pwdata_r   <= '0;
            aw_ready_r     <= 1'b0;
            w_ready_r      <= 1'b0;
            ar_ready_r     <= 1'b0;
            b_valid_r      <= 1'b0;
            b_resp_r       <= 2'b00;
            r_valid_r      <= 1'b0;
            r_data_r       <= '0;
            r_resp_r       <= 2'b00;
            aw_captured    <= 1'b0;
            w_captured     <= 1'b0;
            ar_captured    <= 1'b0;
            is_write       <= 1'b0;
        end else begin
            // Deassert ready pulses each cycle
            aw_ready_r <= 1'b0;
            w_ready_r  <= 1'b0;
            ar_ready_r <= 1'b0;

            // Clear B channel once master acknowledges
            if (b_valid_r && s_axi_bready) b_valid_r <= 1'b0;
            // Clear R channel once master acknowledges
            if (r_valid_r && s_axi_rready) r_valid_r <= 1'b0;

            unique case (state)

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

                    // Capture read address (only when no write pending)
                    if (s_axi_arvalid && !ar_captured && !aw_captured) begin
                        ar_addr_r   <= s_axi_araddr;
                        ar_captured <= 1'b1;
                        ar_ready_r  <= 1'b1;
                    end

                    // Start write — both AW and W captured, B free
                    if (aw_captured && w_captured && !b_valid_r) begin
                        apb_paddr_r   <= aw_addr_r;
                        apb_pwdata_r  <= w_data_r;
                        apb_pwrite_r  <= 1'b1;
                        apb_psel_r    <= 1'b1;
                        apb_penable_r <= 1'b0;
                        is_write      <= 1'b1;
                        aw_captured   <= 1'b0;
                        w_captured    <= 1'b0;
                        state         <= APB_SETUP;

                    // Start read — AR captured, R free
                    end else if (ar_captured && !r_valid_r) begin
                        apb_paddr_r   <= ar_addr_r;
                        apb_pwdata_r  <= '0;
                        apb_pwrite_r  <= 1'b0;
                        apb_psel_r    <= 1'b1;
                        apb_penable_r <= 1'b0;
                        is_write      <= 1'b0;
                        ar_captured   <= 1'b0;
                        state         <= APB_SETUP;
                    end
                end

                // APB SETUP phase: PSEL=1, PENABLE=0 for one cycle
                APB_SETUP: begin
                    apb_penable_r <= 1'b1;
                    state         <= APB_ENABLE;
                end

                // APB ENABLE phase: PSEL=1, PENABLE=1, wait for PREADY
                APB_ENABLE: begin
                    if (apb_pready) begin
                        apb_psel_r    <= 1'b0;
                        apb_penable_r <= 1'b0;

                        if (is_write) begin
                            b_valid_r <= 1'b1;
                            b_resp_r  <= apb_pslverr ? 2'b10 : 2'b00;
                        end else begin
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

    // ----------------------------------------------------------------
    // Peripheral subsystem — all 7 peripherals
    // ----------------------------------------------------------------
    peripheral_subsystem periph_i (
        .clk_i,
        .rst_ni,
        .testmode_i,
        .rtc_i,
        // APB bus
        .apb_paddr_i   (apb_paddr),
        .apb_pwdata_i  (apb_pwdata),
        .apb_pwrite_i  (apb_pwrite),
        .apb_psel_i    (apb_psel),
        .apb_penable_i (apb_penable),
        .apb_prdata_o  (apb_prdata),
        .apb_pready_o  (apb_pready),
        .apb_pslverr_o (apb_pslverr),
        // UART
        .uart_rx_i,
        .uart_tx_o,
        // GPIO
        .gpio_in_i,
        .gpio_out_o,
        .gpio_tx_en_o,
        // SPI
        .spi_clk_o,
        .spi_csn0_o,
        .spi_sdo0_o,
        .spi_sdi0_i,
        // I2C
        .i2c_scl_i,
        .i2c_scl_o,
        .i2c_scl_oe_o,
        .i2c_sda_i,
        .i2c_sda_o,
        .i2c_sda_oe_o,
        // PLIC
        .plic_irq_o,
        .plic_irq_id_o,
        // CLINT
        .clint_timer_irq_o,
        .clint_ipi_o
    );

endmodule
