// =====================================================================
// soc_top.sv
// M_Square-SoC — Full chip top level
//
// Connects:
//   1. core_memory_subsystem  (AXI-Lite xbar)
//   2. peripheral_subsystem   (bridge + all 7 peripherals)
//
// Only two AXI-Lite wires pass between them.
// RISC-V core ports stubbed — connect in step 4.
// =====================================================================

`include "axi/typedef.svh"
`include "axi/assign.svh"
`include "soc_defines.vh"

module soc_top
    import core_memory_pkg::*;
#(
    parameter int unsigned GPIO_WIDTH = 32,
    parameter int unsigned N_SOURCE = 10 
)
(
    input  logic                   clk_i,
    input  logic                   rst_ni,
    input  logic                   test_i,
    input  logic                   rtc_i,

    // ── Verification-exposed AXI-Lite data bus (core TODO step 4) ──
    input  axi_lite_req_t          data_req_i,
    output axi_lite_resp_t         data_resp_o,

    // ── PLIC / CLINT (observed by VIP; core connects in step 4) ──
    output logic                   plic_irq_o,
    output logic [$clog2(N_SOURCE+1)-1:0] plic_irq_id_o,
    output logic [1:0]             clint_timer_irq_o,
    output logic [1:0]             clint_ipi_o,

    // ── UART ─────────────────────────────────────────────────────────
    input  logic                   uart_rx_i,
    output logic                   uart_tx_o,

    // ── GPIO ─────────────────────────────────────────────────────────
    input  logic [GPIO_WIDTH-1:0]  gpio_in_i,
    output logic [GPIO_WIDTH-1:0]  gpio_out_o,
    output logic [GPIO_WIDTH-1:0]  gpio_tx_en_o,

    // ── SPI ──────────────────────────────────────────────────────────
    output logic                   spi_clk_o,
    output logic                   spi_csn0_o,
    output logic                   spi_sdo0_o,
    input  logic                   spi_sdi0_i,

    // ── I2C ──────────────────────────────────────────────────────────
    input  logic                   i2c_scl_i,
    output logic                   i2c_scl_o,
    output logic                   i2c_scl_oe_o,
    input  logic                   i2c_sda_i,
    output logic                   i2c_sda_o,
    output logic                   i2c_sda_oe_o
);

    // ── Reset synchronizer: async assert, sync deassert ──
    logic rst_sync_n;

    rst_sync u_rst_sync (
        .clk_i  ( clk_i      ),
        .rst_ni ( rst_ni     ),
        .rst_no ( rst_sync_n )
    );


    // ----------------------------------------------------------------
    // AXI-Lite signals — only connection between the two subsystems
    // ----------------------------------------------------------------
    axi_lite_req_t  apb_bridge_req;
    axi_lite_resp_t apb_bridge_resp;

    // ----------------------------------------------------------------
    // 1. core_memory_subsystem
    //    Runs the AXI-Lite xbar.
    //    Exposes APB bridge port to connect to peripheral_subsystem.
    //    Boot ROM / SRAMs tied off until step 4.
    // ----------------------------------------------------------------
    core_memory_subsystem i_core_mem (
        .clk_i             ( clk_i            ),
        .rst_ni            ( rst_sync_n ),
        .test_i            ( test_i           ),
        // TODO (step 4): connect RISC-V core instruction bus
        // .instr_req_i    ( core_instr_req   ),
        // .instr_resp_o   ( core_instr_resp  ),
        .data_req_i        ( data_req_i       ),
        .data_resp_o       ( data_resp_o      ),
        .apb_bridge_req_o  ( apb_bridge_req   ),
        .apb_bridge_resp_i ( apb_bridge_resp  )
    );

    // ----------------------------------------------------------------
    // 2. peripheral_subsystem
    //    Contains axi_lite_to_apb bridge + all 7 peripherals.
    //    Takes AXI-Lite directly from xbar.
    // ----------------------------------------------------------------
    peripheral_subsystem #(
        .ADDR_WIDTH ( 32         ),
        .DATA_WIDTH ( 32         ),
        .GPIO_WIDTH ( GPIO_WIDTH ),
        .TIMER_CNT  ( 2          ),
        .N_SOURCE   ( N_SOURCE   ),
        .N_TARGET   ( 1          ),
        .MAX_PRIO   ( 7          )
    ) i_periph (
        .clk_i             ( clk_i            ),
        .rst_ni            ( rst_sync_n ),
        .testmode_i        ( test_i           ),
        .rtc_i             ( rtc_i            ),
        // AXI-Lite — direct from xbar APB bridge port
        .axi_req_i         ( apb_bridge_req   ),
        .axi_resp_o        ( apb_bridge_resp  ),
        // UART
        .uart_rx_i         ( uart_rx_i        ),
        .uart_tx_o         ( uart_tx_o        ),
        // GPIO
        .gpio_in_i         ( gpio_in_i        ),
        .gpio_out_o        ( gpio_out_o       ),
        .gpio_tx_en_o      ( gpio_tx_en_o     ),
        // SPI
        .spi_clk_o         ( spi_clk_o        ),
        .spi_csn0_o        ( spi_csn0_o       ),
        .spi_sdo0_o        ( spi_sdo0_o       ),
        .spi_sdi0_i        ( spi_sdi0_i       ),
        // I2C
        .i2c_scl_i         ( i2c_scl_i        ),
        .i2c_scl_o         ( i2c_scl_o        ),
        .i2c_scl_oe_o      ( i2c_scl_oe_o     ),
        .i2c_sda_i         ( i2c_sda_i        ),
        .i2c_sda_o         ( i2c_sda_o        ),
        .i2c_sda_oe_o      ( i2c_sda_oe_o     ),
        // PLIC — TODO (step 4): connect to RISC-V core
        .plic_irq_o        ( plic_irq_o       ),
        .plic_irq_id_o     ( plic_irq_id_o    ),
        // CLINT — TODO (step 4): connect to RISC-V core
        .clint_timer_irq_o ( clint_timer_irq_o),
        .clint_ipi_o       ( clint_ipi_o      )
    );

    // ----------------------------------------------------------------
    // TODO (step 4): RISC-V RV32IM core
    //
    // Step 1 — declare:
    //   axi_lite_req_t  core_instr_req,  core_data_req;
    //   axi_lite_resp_t core_instr_resp, core_data_resp;
    //
    // Step 2 — uncomment:
    // riscv_core i_core (
    //   .clk_i        ( clk_i              ),
    //   .rst_ni       ( rst_sync_n         ),
    //   .test_i       ( test_i             ),
    //   .instr_req_o  ( core_instr_req     ),
    //   .instr_resp_i ( core_instr_resp    ),
    //   .data_req_o   ( core_data_req      ),
    //   .data_resp_i  ( core_data_resp     ),
    //   .irq_i        ( plic_irq           ),
    //   .irq_id_i     ( plic_irq_id        ), Not Needed Handled by the software
    //   .time_irq_i   ( clint_timer_irq[0] ),
    //   .ipi_i        ( clint_ipi[0]       )
    // );
    // ----------------------------------------------------------------

endmodule

