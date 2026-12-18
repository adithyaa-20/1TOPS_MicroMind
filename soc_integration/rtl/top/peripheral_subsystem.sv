// =====================================================================
// peripheral_subsystem.sv
// M_Square-SoC peripheral block
//
// Contains internally:
//   - axi_lite_to_apb bridge
//   - Address decoder
//   - UART, GPIO, SPI, I2C, Timer, PLIC, CLINT
//
// External interface: AXI-Lite slave port (from core_memory_subsystem)
// =====================================================================

`include "axi/typedef.svh"
`include "axi/assign.svh"
`include "apb/typedef.svh"
`include "apb/assign.svh"
`include "soc_defines.vh"

module peripheral_subsystem
    import apb_pkg::*;
    import core_memory_pkg::*;
#(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned DATA_WIDTH = 32,
    parameter int unsigned GPIO_WIDTH = 32,
    parameter int unsigned TIMER_CNT  = 2,
    parameter int unsigned N_SOURCE   = 10,
    parameter int unsigned N_TARGET   = 1,
    parameter int unsigned MAX_PRIO   = 7,
    parameter int unsigned STRB_WIDTH = DATA_WIDTH / 8
)
(
    input  logic        clk_i,
    input  logic        rst_ni,
    input  logic        testmode_i,
    input  logic        rtc_i,

    // ── AXI-Lite slave port — from core_memory_subsystem xbar ──────
    input  axi_lite_req_t   axi_req_i,
    output axi_lite_resp_t  axi_resp_o,

    // ── UART ────────────────────────────────────────────────────────
    input  logic                   uart_rx_i,
    output logic                   uart_tx_o,

    // ── GPIO ────────────────────────────────────────────────────────
    input  logic [GPIO_WIDTH-1:0]  gpio_in_i,
    output logic [GPIO_WIDTH-1:0]  gpio_out_o,
    output logic [GPIO_WIDTH-1:0]  gpio_tx_en_o,

    // ── SPI ─────────────────────────────────────────────────────────
    output logic        spi_clk_o,
    output logic        spi_csn0_o,
    output logic        spi_sdo0_o,
    input  logic        spi_sdi0_i,

    // ── I2C ─────────────────────────────────────────────────────────
    input  logic        i2c_scl_i,
    output logic        i2c_scl_o,
    output logic        i2c_scl_oe_o,
    input  logic        i2c_sda_i,
    output logic        i2c_sda_o,
    output logic        i2c_sda_oe_o,

    // ── PLIC ────────────────────────────────────────────────────────
    output logic                          plic_irq_o,
    output logic [$clog2(N_SOURCE+1)-1:0] plic_irq_id_o,

    // ── CLINT ───────────────────────────────────────────────────────
    output logic [1:0]  clint_timer_irq_o,
    output logic [1:0]  clint_ipi_o
);

    // ----------------------------------------------------------------
    // Elaboration-time sanity check
    // ----------------------------------------------------------------
`ifndef SYNTHESIS
    initial begin
        if ((6 + (TIMER_CNT * 2)) > N_SOURCE) begin
            $fatal(1,
                "peripheral_subsystem: TIMER_CNT=%0d needs %0d sources but N_SOURCE=%0d",
                TIMER_CNT, 6 + (TIMER_CNT * 2), N_SOURCE);
        end
    end
`endif

    // ----------------------------------------------------------------
    // APB type definitions
    // Generates apb_req_t and apb_resp_t used by bridge and GPIO
    // ----------------------------------------------------------------
    typedef logic [ADDR_WIDTH-1:0] apb_addr_t;
    typedef logic [DATA_WIDTH-1:0] apb_data_t;
    typedef logic [STRB_WIDTH-1:0] apb_strb_t;

    `APB_TYPEDEF_ALL(apb, apb_addr_t, apb_data_t, apb_strb_t)

    // ----------------------------------------------------------------
    // Address map for axi_lite_to_apb bridge
    // One rule — covers full APB peripheral region
    // ----------------------------------------------------------------
    axi_pkg::xbar_rule_32_t [0:0] apb_addr_map;

    assign apb_addr_map[0] = '{
        idx:        32'd0,
        start_addr: `AXI_APB_BRIDGE_START_ADDR,
        end_addr:   `AXI_APB_BRIDGE_END_ADDR
    };

    // ----------------------------------------------------------------
    // APB struct arrays — output of bridge (NoApbSlaves=1)
    // ----------------------------------------------------------------
    apb_req_t  [0:0] apb_req;
    apb_resp_t [0:0] apb_resp;

    // ----------------------------------------------------------------
    // Flat APB wires — unpacked from apb_req[0]
    // Used by all 7 peripheral instantiations below
    // ----------------------------------------------------------------
    logic [ADDR_WIDTH-1:0] apb_paddr;
    logic [DATA_WIDTH-1:0] apb_pwdata;
    logic                  apb_pwrite;
    logic                  apb_psel;
    logic                  apb_penable;
    logic [DATA_WIDTH-1:0] apb_prdata;
    logic                  apb_pready;
    logic                  apb_pslverr;

    // ----------------------------------------------------------------
    // axi_lite_to_apb bridge — converts AXI-Lite → APB struct
    // ----------------------------------------------------------------
    axi_lite_to_apb #(
        .NoApbSlaves      ( 1                         ),
        .NoRules          ( 1                         ),
        .AddrWidth        ( ADDR_WIDTH                ),
        .DataWidth        ( DATA_WIDTH                ),
        .PipelineRequest  ( 1'b0                      ),
        .PipelineResponse ( 1'b0                      ),
        .axi_lite_req_t   ( axi_lite_req_t            ),
        .axi_lite_resp_t  ( axi_lite_resp_t           ),
        .apb_req_t        ( apb_req_t                 ),
        .apb_resp_t       ( apb_resp_t                ),
        .rule_t           ( axi_pkg::xbar_rule_32_t  )
    ) i_axi_to_apb (
        .clk_i           ( clk_i        ),
        .rst_ni          ( rst_ni       ),
        .axi_lite_req_i  ( axi_req_i   ),
        .axi_lite_resp_o ( axi_resp_o  ),
        .apb_req_o       ( apb_req     ),
        .apb_resp_i      ( apb_resp    ),
        .addr_map_i      ( apb_addr_map )
    );

    // ----------------------------------------------------------------
    // Unpack APB struct → flat wires
    // ----------------------------------------------------------------
    assign apb_paddr   = apb_req[0].paddr;
    assign apb_pwdata  = apb_req[0].pwdata;
    assign apb_pwrite  = apb_req[0].pwrite;
    assign apb_psel    = apb_req[0].psel;
    assign apb_penable = apb_req[0].penable;

    // Pack flat response wires → struct back to bridge
    assign apb_resp[0].prdata  = apb_prdata;
    assign apb_resp[0].pready  = apb_pready;
    assign apb_resp[0].pslverr = apb_pslverr;

    // ----------------------------------------------------------------
    // Address decode
    // ----------------------------------------------------------------
    logic sel_uart, sel_gpio, sel_spi, sel_i2c, sel_timer, sel_plic, sel_clint;

    always_comb begin
        sel_uart  = (apb_paddr >= `UART_START_ADDR)  && (apb_paddr <= `UART_END_ADDR);
        sel_gpio  = (apb_paddr >= `GPIO_START_ADDR)  && (apb_paddr <= `GPIO_END_ADDR);
        sel_spi   = (apb_paddr >= `SPI_START_ADDR)   && (apb_paddr <= `SPI_END_ADDR);
        sel_i2c   = (apb_paddr >= `I2C_START_ADDR)   && (apb_paddr <= `I2C_END_ADDR);
        sel_timer = (apb_paddr >= `TIMER_START_ADDR) && (apb_paddr <= `TIMER_END_ADDR);
        sel_plic  = (apb_paddr >= `PLIC_START_ADDR)  && (apb_paddr <= `PLIC_END_ADDR);
        sel_clint = (apb_paddr >= `CLINT_START_ADDR) && (apb_paddr <= `CLINT_END_ADDR);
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
        gpio_req.paddr   = apb_paddr;
        gpio_req.pwdata  = apb_pwdata;
        gpio_req.pwrite  = apb_pwrite;
        gpio_req.psel    = apb_psel & sel_gpio;
        gpio_req.penable = apb_penable;
        gpio_req.pstrb   = '1;
        gpio_req.pprot   = '0;
    end

    // ----------------------------------------------------------------
    // Response mux — 7 peripherals
    // ----------------------------------------------------------------
    always_comb begin
        if (sel_uart) begin
            apb_prdata  = uart_prdata;
            apb_pready  = uart_pready;
            apb_pslverr = uart_pslverr;
        end else if (sel_gpio) begin
            apb_prdata  = gpio_rsp.prdata;
            apb_pready  = gpio_rsp.pready;
            apb_pslverr = gpio_rsp.pslverr;
        end else if (sel_spi) begin
            apb_prdata  = spi_prdata;
            apb_pready  = spi_pready;
            apb_pslverr = spi_pslverr;
        end else if (sel_i2c) begin
            apb_prdata  = i2c_prdata;
            apb_pready  = i2c_pready;
            apb_pslverr = i2c_pslverr;
        end else if (sel_timer) begin
            apb_prdata  = timer_prdata;
            apb_pready  = timer_pready;
            apb_pslverr = timer_pslverr;
        end else if (sel_plic) begin
            apb_prdata  = plic_prdata;
            apb_pready  = plic_pready;
            apb_pslverr = plic_pslverr;
        end else if (sel_clint) begin
            apb_prdata  = clint_prdata;
            apb_pready  = clint_pready;
            apb_pslverr = clint_pslverr;
        end else begin
            apb_prdata  = '0;
            apb_pready  = 1'b1;
            apb_pslverr = 1'b1;
        end
    end

    // ----------------------------------------------------------------
    // Interrupt collection
    // ----------------------------------------------------------------
    logic                     uart_irq;
    logic                     gpio_irq;
    logic [1:0]               spi_irq;
    logic                     i2c_irq;
    logic [(TIMER_CNT*2)-1:0] timer_irq;
    logic [N_SOURCE-1:0]      intr_src;

    always_comb begin
        intr_src    = '0;
        intr_src[0] = 1'b0;
        intr_src[1] = uart_irq;
        intr_src[2] = gpio_irq;
        intr_src[3] = spi_irq[0];
        intr_src[4] = spi_irq[1];
        intr_src[5] = i2c_irq;
        for (int t = 0; t < TIMER_CNT; t++) begin
            intr_src[6 + (t*2)]     = timer_irq[(t*2)];
            intr_src[6 + (t*2) + 1] = timer_irq[(t*2) + 1];
        end
    end

    // ----------------------------------------------------------------
    // UART
    // ----------------------------------------------------------------
    apb_uart uart_i (
        .CLK     ( clk_i                ),
        .RSTN    ( rst_ni               ),
        .PADDR   ( apb_paddr[4:2]       ),
        .PWDATA  ( apb_pwdata           ),
        .PWRITE  ( apb_pwrite           ),
        .PSEL    ( apb_psel & sel_uart  ),
        .PENABLE ( apb_penable          ),
        .PRDATA  ( uart_prdata          ),
        .PREADY  ( uart_pready          ),
        .PSLVERR ( uart_pslverr         ),
        .SIN     ( uart_rx_i            ),
        .SOUT    ( uart_tx_o            ),
        .INT     ( uart_irq             ),
        .CTSN    ( 1'b1                 ),
        .DSRN    ( 1'b1                 ),
        .DCDN    ( 1'b1                 ),
        .RIN     ( 1'b1                 ),
        .RTSN    (                      ),
        .DTRN    (                      ),
        .OUT1N   (                      ),
        .OUT2N   (                      )
    );

    // ----------------------------------------------------------------
    // GPIO
    // ----------------------------------------------------------------
    logic [GPIO_WIDTH-1:0] gpio_in_sync_nc;
    logic [GPIO_WIDTH-1:0] gpio_pin_irq_nc;

    gpio_apb_wrap #(
        .ADDR_WIDTH ( ADDR_WIDTH  ),
        .DATA_WIDTH ( DATA_WIDTH  ),
        .apb_req_t  ( apb_req_t  ),
        .apb_rsp_t  ( apb_resp_t )
    ) gpio_i (
        .clk_i,
        .rst_ni,
        .gpio_in                ( gpio_in_i       ),
        .gpio_out               ( gpio_out_o      ),
        .gpio_tx_en_o           ( gpio_tx_en_o    ),
        .gpio_in_sync_o         ( gpio_in_sync_nc ),
        .global_interrupt_o     ( gpio_irq        ),
        .pin_level_interrupts_o ( gpio_pin_irq_nc ),
        .apb_req_i              ( gpio_req        ),
        .apb_rsp_o              ( gpio_rsp        )
    );

    // ----------------------------------------------------------------
    // SPI Master
    // ----------------------------------------------------------------
    logic [1:0] spi_mode_nc;

    apb_spi_master #(
        .APB_ADDR_WIDTH ( 12 )
    ) spi_i (
        .HCLK     ( clk_i                  ),
        .HRESETn  ( rst_ni                 ),
        .PADDR    ( apb_paddr[11:0]        ),
        .PWDATA   ( apb_pwdata             ),
        .PWRITE   ( apb_pwrite             ),
        .PSEL     ( apb_psel & sel_spi     ),
        .PENABLE  ( apb_penable            ),
        .PRDATA   ( spi_prdata             ),
        .PREADY   ( spi_pready             ),
        .PSLVERR  ( spi_pslverr            ),
        .events_o ( spi_irq               ),
        .spi_clk  ( spi_clk_o            ),
        .spi_csn0 ( spi_csn0_o           ),
        .spi_csn1 (                       ),
        .spi_csn2 (                       ),
        .spi_csn3 (                       ),
        .spi_mode ( spi_mode_nc          ),
        .spi_sdo0 ( spi_sdo0_o           ),
        .spi_sdo1 (                       ),
        .spi_sdo2 (                       ),
        .spi_sdo3 (                       ),
        .spi_sdi0 ( spi_sdi0_i           ),
        .spi_sdi1 ( spi_sdi0_i                 ),
        .spi_sdi2 ( 1'b0                 ),
        .spi_sdi3 ( 1'b0                 )
    );

    // ----------------------------------------------------------------
    // I2C
    // ----------------------------------------------------------------
    apb_i2c #(
        .APB_ADDR_WIDTH ( 12 )
    ) i2c_i (
        .HCLK         ( clk_i                 ),
        .HRESETn      ( rst_ni                ),
        .PADDR        ( apb_paddr[11:0]       ),
        .PWDATA       ( apb_pwdata            ),
        .PWRITE       ( apb_pwrite            ),
        .PSEL         ( apb_psel & sel_i2c    ),
        .PENABLE      ( apb_penable           ),
        .PRDATA       ( i2c_prdata            ),
        .PREADY       ( i2c_pready            ),
        .PSLVERR      ( i2c_pslverr           ),
        .interrupt_o  ( i2c_irq              ),
        .scl_pad_i    ( i2c_scl_i            ),
        .scl_pad_o    ( i2c_scl_o            ),
        .scl_padoen_o ( i2c_scl_oe_o         ),
        .sda_pad_i    ( i2c_sda_i            ),
        .sda_pad_o    ( i2c_sda_o            ),
        .sda_padoen_o ( i2c_sda_oe_o         )
    );

    // ----------------------------------------------------------------
    // Timer
    // ----------------------------------------------------------------
    apb_timer #(
        .APB_ADDR_WIDTH ( 12        ),
        .TIMER_CNT      ( TIMER_CNT )
    ) timer_i (
        .HCLK    ( clk_i                  ),
        .HRESETn ( rst_ni                 ),
        .PADDR   ( apb_paddr[11:0]        ),
        .PWDATA  ( apb_pwdata             ),
        .PWRITE  ( apb_pwrite             ),
        .PSEL    ( apb_psel & sel_timer   ),
        .PENABLE ( apb_penable            ),
        .PRDATA  ( timer_prdata           ),
        .PREADY  ( timer_pready           ),
        .PSLVERR ( timer_pslverr          ),
        .irq_o   ( timer_irq             )
    );

    // ----------------------------------------------------------------
    // PLIC
    // ----------------------------------------------------------------
    plic_apb_wrap #(
        .N_SOURCE ( N_SOURCE ),
        .N_TARGET ( N_TARGET ),
        .MAX_PRIO ( MAX_PRIO )
    ) plic_i (
        .clk_i,
        .rst_ni,
        .paddr_i    ( 32'(apb_paddr[11:0])    ),
        .pwdata_i   ( apb_pwdata             ),
        .pwrite_i   ( apb_pwrite             ),
        .psel_i     ( apb_psel & sel_plic    ),
        .penable_i  ( apb_penable            ),
        .prdata_o   ( plic_prdata            ),
        .pready_o   ( plic_pready            ),
        .pslverr_o  ( plic_pslverr           ),
        .intr_src_i ( intr_src              ),
        .irq_o      ( plic_irq_o            ),
        .irq_id_o   ( plic_irq_id_o         )
    );

    // ----------------------------------------------------------------
    // CLINT
    // ----------------------------------------------------------------
    clint_apb_wrap clint_i (
        .clk_i,
        .rst_ni,
        .testmode_i,
        .rtc_i,
        .paddr_i     ( apb_paddr              ),
        .pwdata_i    ( apb_pwdata             ),
        .pwrite_i    ( apb_pwrite             ),
        .psel_i      ( apb_psel & sel_clint   ),
        .penable_i   ( apb_penable            ),
        .prdata_o    ( clint_prdata           ),
        .pready_o    ( clint_pready           ),
        .pslverr_o   ( clint_pslverr          ),
        .timer_irq_o ( clint_timer_irq_o     ),
        .ipi_o       ( clint_ipi_o           )
    );

endmodule

