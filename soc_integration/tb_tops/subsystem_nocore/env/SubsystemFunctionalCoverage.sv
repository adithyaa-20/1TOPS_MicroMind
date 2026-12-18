`ifndef SUBSYSTEMFUNCTIONALCOVERAGE_INCLUDED_
`define SUBSYSTEMFUNCTIONALCOVERAGE_INCLUDED_

`uvm_analysis_imp_decl(_sfc_wa)
`uvm_analysis_imp_decl(_sfc_wr)
`uvm_analysis_imp_decl(_sfc_ra)
`uvm_analysis_imp_decl(_sfc_rd)

class SubsystemFunctionalCoverage extends uvm_component;
  `uvm_component_utils(SubsystemFunctionalCoverage)

  uvm_analysis_imp_sfc_wa #(Axi4LiteMasterWriteTransaction, SubsystemFunctionalCoverage) wrAddrImp;
  uvm_analysis_imp_sfc_wr #(Axi4LiteMasterWriteTransaction, SubsystemFunctionalCoverage) wrRespImp;
  uvm_analysis_imp_sfc_ra #(Axi4LiteMasterReadTransaction,  SubsystemFunctionalCoverage) rdAddrImp;
  uvm_analysis_imp_sfc_rd #(Axi4LiteMasterReadTransaction,  SubsystemFunctionalCoverage) rdDataImp;

  bit [31:0] wr_addr_q[$];
  bit [31:0] rd_addr_q[$];
  int unsigned unpaired_cnt;

  bit [31:0] sampled_addr;
  bit [1:0]  sampled_resp;
  bit        sampled_is_write;

  bit [31:0] prev_addr;
  bit        prev_valid;
  bit        concurrency_same_periph;
  bit        concurrency_diff_periph;

  covergroup addr_map_cg;
    option.per_instance = 1;
    cp_peripheral: coverpoint sampled_addr {
      bins uart  = {[subsystem_addr_map_pkg::UART_R.lo  : subsystem_addr_map_pkg::UART_R.hi]};
      bins gpio  = {[subsystem_addr_map_pkg::GPIO_R.lo  : subsystem_addr_map_pkg::GPIO_R.hi]};
      bins spi   = {[subsystem_addr_map_pkg::SPI_R.lo   : subsystem_addr_map_pkg::SPI_R.hi]};
      bins i2c   = {[subsystem_addr_map_pkg::I2C_R.lo   : subsystem_addr_map_pkg::I2C_R.hi]};
      bins timer = {[subsystem_addr_map_pkg::TIMER_R.lo : subsystem_addr_map_pkg::TIMER_R.hi]};
      bins plic  = {[subsystem_addr_map_pkg::PLIC_R.lo  : subsystem_addr_map_pkg::PLIC_R.hi]};
      bins clint = {[subsystem_addr_map_pkg::CLINT_R.lo : subsystem_addr_map_pkg::CLINT_R.hi]};
      bins illegal_low = {[32'h0000_0000 : subsystem_addr_map_pkg::UART_R.lo - 1]};
      bins illegal_gap = default;
    }
    cp_direction: coverpoint sampled_is_write {
      bins write = {1};
      bins read  = {0};
    }
    cx_peripheral_x_direction: cross cp_peripheral, cp_direction;
  endgroup : addr_map_cg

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
      bins okay   = {2'b00};
      bins slverr = {2'b10};
      bins other  = default;
    }
    cx_peripheral_x_resp: cross cp_peripheral, cp_resp;
  endgroup : response_cg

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

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    wrAddrImp = new("wrAddrImp", this);
    wrRespImp = new("wrRespImp", this);
    rdAddrImp = new("rdAddrImp", this);
    rdDataImp = new("rdDataImp", this);
  endfunction : build_phase

  function void write_sfc_wa(Axi4LiteMasterWriteTransaction t);
    wr_addr_q.push_back(t.awaddr);
  endfunction

  function void write_sfc_ra(Axi4LiteMasterReadTransaction t);
    rd_addr_q.push_back(t.araddr);
  endfunction

  function void write_sfc_wr(Axi4LiteMasterWriteTransaction t);
    if (wr_addr_q.size() == 0) begin unpaired_cnt++; return; end
    sampled_addr = wr_addr_q.pop_front();
    sampled_resp = t.bresp;
    do_sample(1'b1);
  endfunction

  function void write_sfc_rd(Axi4LiteMasterReadTransaction t);
    if (rd_addr_q.size() == 0) begin unpaired_cnt++; return; end
    sampled_addr = rd_addr_q.pop_front();
    sampled_resp = t.rresp;
    do_sample(1'b0);
  endfunction

  function void do_sample(bit is_write);
    sampled_is_write = is_write;
    addr_map_cg.sample();
    response_cg.sample();
    concurrency_same_periph = prev_valid && (peripheral_of(sampled_addr) == peripheral_of(prev_addr));
    concurrency_diff_periph = prev_valid && (peripheral_of(sampled_addr) != peripheral_of(prev_addr));
    concurrency_cg.sample();
    prev_addr  = sampled_addr;
    prev_valid = 1'b1;
  endfunction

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
      $sformatf("addr_map_cg=%0.2f%% response_cg=%0.2f%% concurrency_cg=%0.2f%% unpaired=%0d",
                addr_map_cg.get_coverage(), response_cg.get_coverage(), concurrency_cg.get_coverage(), unpaired_cnt),
      UVM_LOW)
  endfunction : report_phase

endclass : SubsystemFunctionalCoverage

`endif
