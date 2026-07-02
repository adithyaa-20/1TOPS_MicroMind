// =====================================================================
// soc_top.sv
// Team MicroMind — Full chip top level
//
// Hierarchy:
//   soc_top
//   ├── core_memory_subsystem   (AXI-Lite xbar — Boot ROM/SRAMs tied off)
//   ├── axi_lite_to_apb         (AXI-Lite → APB bridge)
//   └── peripheral_subsystem    (UART, GPIO, SPI, I2C, Timer, PLIC, CLINT)
//
// RISC-V core ports are stubbed with TODO markers.
// Uncomment and connect when core RTL is ready (step 4).
// =====================================================================

`include "axi/typedef.svh"
`include "axi/assign.svh"
`include "apb/typedef.svh"
`include "soc_defines.vh"

module soc_top
  import core_memory_pkg::*;
(
  input  logic        clk_i,
  input  logic        rst_ni,
  input  logic        test_i,
  input  logic        rtc_i,       // 32.768 kHz RTC tick for CLINT

  // ── UART ─────────────────────────────────────────────────────────
  input  logic        uart_rx_i,
  output logic        uart_tx_o,

  // ── GPIO ─────────────────────────────────────────────────────────
  input  logic [31:0] gpio_in_i,
  output logic [31:0] gpio_out_o,
  output logic [31:0] gpio_tx_en_o,

  // ── SPI ──────────────────────────────────────────────────────────
  output logic        spi_clk_o,
  output logic        spi_csn0_o,
  output logic        spi_sdo0_o,
  input  logic        spi_sdi0_i,

  // ── I2C ──────────────────────────────────────────────────────────
  input  logic        i2c_scl_i,
  output logic        i2c_scl_o,
  output logic        i2c_scl_oe_o,
  input  logic        i2c_sda_i,
  output logic        i2c_sda_o,
  output logic        i2c_sda_oe_o
);

  // ----------------------------------------------------------------
  // APB type definitions
  // Used by axi_lite_to_apb bridge instantiation.
  // peripheral_subsystem uses flat wires — no conflict.
  // ----------------------------------------------------------------
  localparam int unsigned APB_ADDR_W = 32;
  localparam int unsigned APB_DATA_W = 32;
  localparam int unsigned APB_STRB_W = APB_DATA_W / 8;

  typedef logic [APB_ADDR_W-1:0] apb_addr_t;
  typedef logic [APB_DATA_W-1:0] apb_data_t;
  typedef logic [APB_STRB_W-1:0] apb_strb_t;

  // Generates apb_req_t and apb_resp_t
  `APB_TYPEDEF_ALL(apb, apb_addr_t, apb_data_t, apb_strb_t)

  // ----------------------------------------------------------------
  // AXI-Lite signals between core_memory_subsystem and bridge
  // ----------------------------------------------------------------
  axi_lite_req_t  apb_bridge_req;
  axi_lite_resp_t apb_bridge_resp;

  // ----------------------------------------------------------------
  // APB struct arrays from/to bridge (NoApbSlaves=1)
  // ----------------------------------------------------------------
  apb_req_t  [0:0] apb_req;
  apb_resp_t [0:0] apb_resp;

  // ----------------------------------------------------------------
  // Flat APB wires to peripheral_subsystem
  // Unpacked from apb_req[0] struct below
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
  // Interrupt wires
  // Connected to RISC-V core in step 4
  // ----------------------------------------------------------------
  logic        plic_irq;
  logic [3:0]  plic_irq_id;     // $clog2(N_SOURCE+1) = $clog2(9) = 4
  logic [1:0]  clint_timer_irq;
  logic [1:0]  clint_ipi;

  // ----------------------------------------------------------------
  // Address map for axi_lite_to_apb bridge
  // One rule — entire APB peripheral region
  // ----------------------------------------------------------------
  axi_pkg::xbar_rule_32_t [0:0] apb_addr_map;

  assign apb_addr_map[0] = '{
    idx:        32'd0,
    start_addr: `AXI_APB_BRIDGE_START_ADDR,
    end_addr:   `AXI_APB_BRIDGE_END_ADDR
  };

  // ----------------------------------------------------------------
  // core_memory_subsystem
  // Instantiates AXI-Lite xbar.
  // APB bridge AXI-Lite port exposed here.
  // Boot ROM / SRAM ports tied off (step 4).
  // ----------------------------------------------------------------
  core_memory_subsystem i_core_mem (
    .clk_i             (clk_i),
    .rst_ni            (rst_ni),
    .test_i            (test_i),
    // TODO (step 4): connect RISC-V core instruction bus
    // .instr_req_i    (core_instr_req),
    // .instr_resp_o   (core_instr_resp),
    // TODO (step 4): connect RISC-V core data bus
    // .data_req_i     (core_data_req),
    // .data_resp_o    (core_data_resp),
    .apb_bridge_req_o  (apb_bridge_req),
    .apb_bridge_resp_i (apb_bridge_resp)
  );

  // ----------------------------------------------------------------
  // AXI-Lite to APB bridge
  // Converts AXI-Lite struct → APB struct (NoApbSlaves=1)
  // ----------------------------------------------------------------
  axi_lite_to_apb #(
    .NoApbSlaves      (1),
    .NoRules          (1),
    .AddrWidth        (APB_ADDR_W),
    .DataWidth        (APB_DATA_W),
    .PipelineRequest  (1'b0),
    .PipelineResponse (1'b0),
    .axi_lite_req_t   (axi_lite_req_t),
    .axi_lite_resp_t  (axi_lite_resp_t),
    .apb_req_t        (apb_req_t),
    .apb_resp_t       (apb_resp_t),
    .rule_t           (axi_pkg::xbar_rule_32_t)
  ) i_axi_to_apb (
    .clk_i           (clk_i),
    .rst_ni          (rst_ni),
    .axi_lite_req_i  (apb_bridge_req),
    .axi_lite_resp_o (apb_bridge_resp),
    .apb_req_o       (apb_req),
    .apb_resp_i      (apb_resp),
    .addr_map_i      (apb_addr_map)
  );

  // ----------------------------------------------------------------
  // Unpack APB struct → flat wires for peripheral_subsystem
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
  // peripheral_subsystem
  // All 7 peripherals: UART, GPIO, SPI, I2C, Timer, PLIC, CLINT
  // ----------------------------------------------------------------
  peripheral_subsystem #(
    .ADDR_WIDTH (32),
    .DATA_WIDTH (32),
    .GPIO_WIDTH (32),
    .TIMER_CNT  (2),
    .N_SOURCE   (8),
    .N_TARGET   (1),
    .MAX_PRIO   (7)
  ) i_periph (
    .clk_i             (clk_i),
    .rst_ni            (rst_ni),
    .testmode_i        (test_i),
    .rtc_i             (rtc_i),

    // APB flat wires
    .apb_paddr_i       (apb_paddr),
    .apb_pwdata_i      (apb_pwdata),
    .apb_pwrite_i      (apb_pwrite),
    .apb_psel_i        (apb_psel),
    .apb_penable_i     (apb_penable),
    .apb_prdata_o      (apb_prdata),
    .apb_pready_o      (apb_pready),
    .apb_pslverr_o     (apb_pslverr),

    // UART
    .uart_rx_i         (uart_rx_i),
    .uart_tx_o         (uart_tx_o),

    // GPIO
    .gpio_in_i         (gpio_in_i),
    .gpio_out_o        (gpio_out_o),
    .gpio_tx_en_o      (gpio_tx_en_o),

    // SPI
    .spi_clk_o         (spi_clk_o),
    .spi_csn0_o        (spi_csn0_o),
    .spi_sdo0_o        (spi_sdo0_o),
    .spi_sdi0_i        (spi_sdi0_i),

    // I2C
    .i2c_scl_i         (i2c_scl_i),
    .i2c_scl_o         (i2c_scl_o),
    .i2c_scl_oe_o      (i2c_scl_oe_o),
    .i2c_sda_i         (i2c_sda_i),
    .i2c_sda_o         (i2c_sda_o),
    .i2c_sda_oe_o      (i2c_sda_oe_o),

    // PLIC — TODO (step 4): connect to RISC-V core irq ports
    .plic_irq_o        (plic_irq),
    .plic_irq_id_o     (plic_irq_id),

    // CLINT — TODO (step 4): connect to RISC-V core timer/ipi ports
    .clint_timer_irq_o (clint_timer_irq),
    .clint_ipi_o       (clint_ipi)
  );

  // ----------------------------------------------------------------
  // TODO (step 4): RISC-V RV32IM core instantiation
  //
  // Declare these signals first:
  //   axi_lite_req_t  core_instr_req,  core_data_req;
  //   axi_lite_resp_t core_instr_resp, core_data_resp;
  //
  // Then uncomment:
  // riscv_core i_core (
  //   .clk_i        (clk_i),
  //   .rst_ni       (rst_ni),
  //   .instr_req_o  (core_instr_req),
  //   .instr_resp_i (core_instr_resp),
  //   .data_req_o   (core_data_req),
  //   .data_resp_i  (core_data_resp),
  //   .irq_i        (plic_irq),
  //   .irq_id_i     (plic_irq_id),
  //   .time_irq_i   (clint_timer_irq[0]),
  //   .ipi_i        (clint_ipi[0])
  // );
  // ----------------------------------------------------------------

endmodule
