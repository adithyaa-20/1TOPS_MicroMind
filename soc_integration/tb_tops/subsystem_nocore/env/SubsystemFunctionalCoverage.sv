`ifndef SUBSYSTEMFUNCTIONALCOVERAGE_INCLUDED_
`define SUBSYSTEMFUNCTIONALCOVERAGE_INCLUDED_

class SubsystemFunctionalCoverage extends uvm_subscriber #(Axi4LiteMasterWriteTransaction);
  `uvm_component_utils(SubsystemFunctionalCoverage)

  // ── Sampled fields — populated in write() before each covergroup sample ──
  bit [31:0] sampled_addr;
  bit [1:0]  sampled_resp;
  bit        sampled_is_write;

  // ── Address-map coverage: every peripheral range hit, boundaries, illegal ──
  covergroup addr_map_cg;
    option.per_instance = 1;
    cp_peripheral: coverpoint sampled_addr {
      bins uart   = {[subsystem_addr_map_pkg::UART_R.lo  : subsystem_addr_map_pkg::UART_R.hi]};
      bins gpio   = {[subsystem_addr_map_pkg::GPIO_R.lo  : subsystem_addr_map_pkg::GPIO_R.hi]};
      bins spi    = {[subsystem_addr_map_pkg::SPI_R.lo   : subsystem_addr_map_pkg::SPI_R.hi]};
      bins i2c    = {[subsystem_addr_map_pkg::I2C_R.lo   : subsystem_addr_map_pkg::I2C_R.hi]};
      bins timer  = {[subsystem_addr_map_pkg::TIMER_R.lo : subsystem_addr_map_pkg::TIMER_R.hi]};
      bins plic   = {[subsystem_addr_map_pkg::PLIC_R.lo  : subsystem_addr_map_pkg::PLIC_R.hi]};
      bins clint  = {[subsystem_addr_map_pkg::CLINT_R.lo : subsystem_addr_map_pkg::CLINT_R.hi]};
      bins illegal_low  = {[32'h0000_0000 : subsystem_addr_map_pkg::UART_R.lo - 1]};
      bins illegal_gap  = default;
    }
    cp_boundary: coverpoint sampled_addr {
      bins uart_start  = {subsystem_addr_map_pkg::UART_R.lo};
      bins uart_end    = {subsystem_addr_map_pkg::UART_R.hi};
      bins gpio_start  = {subsystem_addr_map_pkg::GPIO_R.lo};
      bins gpio_end    = {subsystem_addr_map_pkg::GPIO_R.hi};
      bins spi_start   = {subsystem_addr_map_pkg::SPI_R.lo};
      bins spi_end     = {subsystem_addr_map_pkg::SPI_R.hi};
      bins i2c_start   = {subsystem_addr_map_pkg::I2C_R.lo};
      bins i2c_end     = {subsystem_addr_map_pkg::I2C_R.hi};
      bins timer_start = {subsystem_addr_map_pkg::TIMER_R.lo};
      bins timer_end   = {subsystem_addr_map_pkg::TIMER_R.hi};
      bins plic_start  = {subsystem_addr_map_pkg::PLIC_R.lo};
      bins plic_end    = {subsystem_addr_map_pkg::PLIC_R.hi};
      bins clint_start = {subsystem_addr_map_pkg::CLINT_R.lo};
      bins clint_end   = {subsystem_addr_map_pkg::CLINT_R.hi};
      bins other       = default;
    }
    cp_direction: coverpoint sampled_is_write {
      bins write = {1};
      bins read  = {0};
    }
    cx_peripheral_x_direction: cross cp_peripheral, cp_direction;
  endgroup : addr_map_cg

  // ── Response-type coverage: OKAY / SLVERR observed per peripheral ────────
  covergroup response_cg;
    option.per_instance = 1;
    cp_peripheral: coverpoint sampled_addr {
      bins uart  = {[subsystem_addr_map_pkg::UART_R.lo  : subsystem_addr_map_pkg::UART_R.hi]};
      bins gpio  = {[subsystem_addr_map_pkg::GPIO_R.lo  : subsystem_addr_map_pkg::GPIO_R.hi]};
      bins spi   = {[subsystem_addr_map_pkg::SPI_R.lo   : subsystem_addr_map_pkg::SPI_R.hi]};
      bins i2c   = {[subsystem_addr_map_pkg::I2C_R.lo   : subsystem_addr_map_pkg::I2C_R.hi]};
      bins timer = {[subsystem_addr_map_pkg::TIMER_R.lo : subsystem_addr_map_pkg::TIMER_R.hi]};
      bins plic  = {[subsystem_addr_map_pkg::PLIC_R.lo  : subsystem_addr_map_pkg::PLIC_R.hi]};
      bins clint = {[subsystem_addr_map_pkg::CLINT_R.lo : subsystem_addr_map_pkg::CLINT_R.hi]};
      bins other = default;
    }
    cp_resp: coverpoint sampled_resp {
      bins okay   = {2'b00}; // axi_pkg::RESP_OKAY
      bins slverr = {2'b10}; // axi_pkg::RESP_SLVERR
      bins other  = default;
    }
    cx_peripheral_x_resp: cross cp_peripheral, cp_resp;
  endgroup : response_cg

  // ── Concurrency coverage: same-peripheral / different-peripheral / pending ─
  bit [31:0] prev_addr;
  bit        prev_valid;
  bit        concurrency_same_periph;
  bit        concurrency_diff_periph;

  covergroup concurrency_cg;
    option.per_instance = 1;
    cp_same_periph: coverpoint concurrency_same_periph { bins hit = {1}; }
    cp_diff_periph: coverpoint concurrency_diff_periph { bins hit = {1}; }
  endgroup : concurrency_cg

  function new(string name = "SubsystemFunctionalCoverage", uvm_component parent = null);
    super.new(name, parent);
    addr_map_cg    = new();
    response_cg    = new();
    concurrency_cg = new();
  endfunction : new

  // ── uvm_subscriber's write() — called by analysis port connection ────────
  function void write(Axi4LiteMasterWriteTransaction t);
    // ASSUMPTION: field names (awaddr, bresp) inferred from interface
    // signal names confirmed earlier in this project — verify against the
    // actual Axi4LiteMasterWriteTransaction class before trusting coverage
    // numbers.
    sampled_addr     = t.awaddr;
    sampled_resp     = t.bresp;
    sampled_is_write = 1'b1;

    addr_map_cg.sample();
    response_cg.sample();

    concurrency_same_periph = prev_valid && (peripheral_of(t.awaddr) == peripheral_of(prev_addr));
    concurrency_diff_periph = prev_valid && (peripheral_of(t.awaddr) != peripheral_of(prev_addr));
    concurrency_cg.sample();

    prev_addr  = t.awaddr;
    prev_valid = 1'b1;
  endfunction : write

  // ── Helper: map an address to a peripheral index for concurrency checks ──
  function int peripheral_of(bit [31:0] addr);
    if (addr inside {[subsystem_addr_map_pkg::UART_R.lo  : subsystem_addr_map_pkg::UART_R.hi]})  return 0;
    if (addr inside {[subsystem_addr_map_pkg::GPIO_R.lo  : subsystem_addr_map_pkg::GPIO_R.hi]})  return 1;
    if (addr inside {[subsystem_addr_map_pkg::SPI_R.lo   : subsystem_addr_map_pkg::SPI_R.hi]})   return 2;
    if (addr inside {[subsystem_addr_map_pkg::I2C_R.lo   : subsystem_addr_map_pkg::I2C_R.hi]})   return 3;
    if (addr inside {[subsystem_addr_map_pkg::TIMER_R.lo : subsystem_addr_map_pkg::TIMER_R.hi]}) return 4;
    if (addr inside {[subsystem_addr_map_pkg::PLIC_R.lo  : subsystem_addr_map_pkg::PLIC_R.hi]})  return 5;
    if (addr inside {[subsystem_addr_map_pkg::CLINT_R.lo : subsystem_addr_map_pkg::CLINT_R.hi]}) return 6;
    return -1;
  endfunction : peripheral_of

  function void report_phase(uvm_phase phase);
    `uvm_info("COVERAGE_REPORT",
      $sformatf("addr_map_cg=%0.2f%% response_cg=%0.2f%% concurrency_cg=%0.2f%%",
                addr_map_cg.get_coverage(), response_cg.get_coverage(), concurrency_cg.get_coverage()),
      UVM_LOW)
  endfunction : report_phase

endclass : SubsystemFunctionalCoverage

`endif
