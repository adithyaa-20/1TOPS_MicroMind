`ifndef SOC_DEFINES_VH
`define SOC_DEFINES_VH
// Number of APB peripherals
`define NB_PERIPH       7
// UART - 0x3000_0000
`define UART_START_ADDR  32'h3000_0000
`define UART_END_ADDR    32'h3000_0FFF
// GPIO - 0x3000_1000
`define GPIO_START_ADDR  32'h3000_1000
`define GPIO_END_ADDR    32'h3000_1FFF
// SPI - 0x3000_2000
`define SPI_START_ADDR   32'h3000_2000
`define SPI_END_ADDR     32'h3000_2FFF
// I2C - 0x3000_3000
`define I2C_START_ADDR   32'h3000_3000
`define I2C_END_ADDR     32'h3000_3FFF
// TIMER - 0x3000_4000
`define TIMER_START_ADDR 32'h3000_4000
`define TIMER_END_ADDR   32'h3000_4FFF
// PLIC - 0x3000_5000
`define PLIC_START_ADDR  32'h3000_5000
`define PLIC_END_ADDR    32'h3000_5FFF
// CLINT - 0x3001_0000
`define CLINT_START_ADDR 32'h3001_0000
`define CLINT_END_ADDR   32'h3001_BFFF

// ---------------------------------------------------------------------
// Core / Memory subsystem (AXI-Lite side) - added for core_memory_subsystem
// ---------------------------------------------------------------------
// Boot ROM - 0x0000_0000
`define BOOTROM_START_ADDR        32'h0000_0000
`define BOOTROM_END_ADDR          32'h0000_0FFF
// Debug Module - 0x0000_1000  [RESERVED ONLY, not wired to a port yet -
// pulp-platform/riscv-dbg integration not yet decided. Do not reallocate.]
`define DEBUG_MODULE_START_ADDR   32'h0000_1000
`define DEBUG_MODULE_END_ADDR     32'h0000_1FFF
// Instruction SRAM - 0x0001_0000
`define INSTR_SRAM_START_ADDR     32'h0001_0000
`define INSTR_SRAM_END_ADDR       32'h0001_7FFF
// Data SRAM - 0x0002_0000
`define DATA_SRAM_START_ADDR      32'h0002_0000
`define DATA_SRAM_END_ADDR        32'h0002_7FFF
// AXI-APB Bridge - 0x3000_0000 (spans the entire existing peripheral
// region above, UART_START_ADDR through CLINT_END_ADDR inclusive)
`define AXI_APB_BRIDGE_START_ADDR 32'h3000_0000
`define AXI_APB_BRIDGE_END_ADDR   32'h3001_BFFF
`endif

