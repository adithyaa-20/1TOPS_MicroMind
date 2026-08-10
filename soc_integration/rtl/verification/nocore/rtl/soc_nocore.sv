// =====================================================================
// soc_nocore.sv
// M_Square-SoC — Coreless top level for UVM verification (Step 5)
//
// Same as soc_top.sv, except the RISC-V core instr/data AXI-Lite
// buses are exposed as top-level ports instead of being driven by
// the (not-yet-integrated) core. A UVM AXI master agent drives these
// ports to emulate CPU traffic per the "SoC verification without
// core" strategy.
//
// Connects:
//   1. core_memory_subsystem  (AXI-Lite xbar) — instr/data ports exposed
//   2. peripheral_subsystem   (bridge + all 7 peripherals)
//
// Peripheral pin-level IO (UART/GPIO/SPI/I2C) stays exposed for the
// existing UART/GPIO/SPI/I2C VIPs.
// =====================================================================

`include "axi/typedef.svh"
`include "axi/assign.svh"
`include "soc_defines.vh"

module soc_nocore
    import core_memory_pkg::*;
#(
    parameter int unsigned GPIO_WIDTH = 32
)
(
    input  logic                   clk_i,
    input  logic                   rst_ni,
    input  logic                   test_i,
    input  logic                   rtc_i,

    // ── RISC-V core instruction bus — driven by UVM AXI VIP ─────────
    input  axi_lite_req_t          instr_req_i,
    output axi_lite_resp_t         instr_resp_o,

    // ── RISC-V core data bus — driven by UVM AXI VIP ────────────────
    input  axi_lite_req_t          data_req_i,
    output axi_lite_resp_t         data_resp_o,

    // ── Interrupt lines out to IRQ VIP ───────────────────────────────
    output logic                   plic_irq_o,
    output logic [3:0]             plic_irq_id_o,     // $clog2(N_SOURCE+1)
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

    // ----------------------------------------------------------------
    // AXI-Lite signals — only connection between the two subsystems
    // ----------------------------------------------------------------
    axi_lite_req_t  apb_bridge_req;
    axi_lite_resp_t apb_bridge_resp;

    // ----------------------------------------------------------------
    // 1. core_memory_subsystem
    //    Runs the AXI-Lite xbar.
    //    instr/data ports driven externally by the UVM AXI master agent.
    //    Boot ROM / SRAMs tied off until step 4.
    // ----------------------------------------------------------------
    core_memory_subsystem i_core_mem (
        .clk_i             ( clk_i            ),
        .rst_ni            ( rst_ni           ),
        .test_i            ( test_i           ),
        .instr_req_i       ( instr_req_i      ),
        .instr_resp_o      ( instr_resp_o     ),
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
        .N_SOURCE   ( 8          ),
        .N_TARGET   ( 1          ),
        .MAX_PRIO   ( 7          )
    ) i_periph (
        .clk_i             ( clk_i            ),
        .rst_ni            ( rst_ni           ),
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
        // PLIC — out to IRQ VIP
        .plic_irq_o        ( plic_irq_o       ),
        .plic_irq_id_o     ( plic_irq_id_o    ),
        // CLINT — out to IRQ VIP
        .clint_timer_irq_o ( clint_timer_irq_o ),
        .clint_ipi_o       ( clint_ipi_o       )
    );

endmodule
