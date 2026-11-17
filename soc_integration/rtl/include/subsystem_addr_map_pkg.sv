// ============================================================
// File: rtl/include/subsystem_addr_map_pkg.sv
// Purpose: Address-map reference package for subsystem no-core
//          verification. Defines the legal address range for
//          each peripheral so tests can check decode behavior,
//          boundaries, and detect aliasing.
// Verification-side only — does not touch DUT RTL.
// Confirmed against: SOC Memory Map Architecture doc (matches).
// ============================================================

package subsystem_addr_map_pkg;

  typedef struct {
    bit [31:0] lo;
    bit [31:0] hi;
    string     name;
  } periph_range_t;

  parameter periph_range_t UART_R  = '{32'h3000_0000, 32'h3000_0FFF, "UART"};
  parameter periph_range_t GPIO_R  = '{32'h3000_1000, 32'h3000_1FFF, "GPIO"};
  parameter periph_range_t SPI_R   = '{32'h3000_2000, 32'h3000_2FFF, "SPI"};
  parameter periph_range_t I2C_R   = '{32'h3000_3000, 32'h3000_3FFF, "I2C"};
  parameter periph_range_t TIMER_R = '{32'h3000_4000, 32'h3000_4FFF, "TIMER"};
  parameter periph_range_t PLIC_R  = '{32'h3000_5000, 32'h3000_5FFF, "PLIC"};
  parameter periph_range_t CLINT_R = '{32'h3001_0000, 32'h3001_BFFF, "CLINT"};

endpackage : subsystem_addr_map_pkg
