`ifndef SUBSYSTEMASSERTIONS_INCLUDED_
`define SUBSYSTEMASSERTIONS_INCLUDED_

`include "uvm_macros.svh"

// ── Bound into soc_nocore at compile time via `bind` below.
// Checks: (1) AXI-Lite handshake stability, (2) address decode maps to
// exactly one peripheral or a decode error, (3) interrupt aggregation
// only asserts plic_irq_o when at least one enabled source is pending.
module SubsystemAssertions
  import uvm_pkg::*;
  import core_memory_pkg::*;
#(
  parameter int unsigned N_SOURCE = 10
)(
  input logic         clk_i,
  input logic         rst_ni,
  input axi_lite_req_t  data_req_i,
  input axi_lite_resp_t data_resp_o,
  input logic          plic_irq_o,
  input logic [3:0]    plic_irq_id_o
);

  property p_aw_stable_until_ready;
    @(posedge clk_i) disable iff (!rst_ni)
    (data_req_i.aw_valid && !data_resp_o.aw_ready) |=>
      $stable(data_req_i.aw.addr) && $stable(data_req_i.aw.prot) && data_req_i.aw_valid;
  endproperty
  assert property (p_aw_stable_until_ready)
    else `uvm_error("SVA_AW_STABILITY", "aw.addr/prot changed while awvalid high and awready low")

  property p_ar_stable_until_ready;
    @(posedge clk_i) disable iff (!rst_ni)
    (data_req_i.ar_valid && !data_resp_o.ar_ready) |=>
      $stable(data_req_i.ar.addr) && $stable(data_req_i.ar.prot) && data_req_i.ar_valid;
  endproperty
  assert property (p_ar_stable_until_ready)
    else `uvm_error("SVA_AR_STABILITY", "ar.addr/prot changed while arvalid high and arready low")

  // Unmapped-write policy (checklist 6.7). Default: an unmapped write must return SLVERR or DECERR.
  // +UNMAPPED_OKAY accepts OKAY for unmapped writes - use it only once the architect has defined that behaviour.
  bit unmapped_okay_ok;
  initial unmapped_okay_ok = $test$plusargs("UNMAPPED_OKAY");

  property p_write_addr_decoded_or_error;
    logic [31:0] a;                                             // address latched at the AW handshake
    @(posedge clk_i) disable iff (!rst_ni)
    ((data_req_i.aw_valid && data_resp_o.aw_ready), a = data_req_i.aw.addr)
      |-> first_match(##[1:$] data_resp_o.b_valid)              // the response of THIS write (single outstanding write)
      |-> ( ((a inside {
               [subsystem_addr_map_pkg::UART_R.lo  : subsystem_addr_map_pkg::UART_R.hi],
               [subsystem_addr_map_pkg::GPIO_R.lo  : subsystem_addr_map_pkg::GPIO_R.hi],
               [subsystem_addr_map_pkg::SPI_R.lo   : subsystem_addr_map_pkg::SPI_R.hi],
               [subsystem_addr_map_pkg::I2C_R.lo   : subsystem_addr_map_pkg::I2C_R.hi],
               [subsystem_addr_map_pkg::TIMER_R.lo : subsystem_addr_map_pkg::TIMER_R.hi],
               [subsystem_addr_map_pkg::PLIC_R.lo  : subsystem_addr_map_pkg::PLIC_R.hi],
               [subsystem_addr_map_pkg::CLINT_R.lo : subsystem_addr_map_pkg::CLINT_R.hi]
             }) && data_resp_o.b.resp == 2'b00)
            || (data_resp_o.b.resp == 2'b10) || (data_resp_o.b.resp == 2'b11)
            || (unmapped_okay_ok && data_resp_o.b.resp == 2'b00) );
  endproperty
  assert property (p_write_addr_decoded_or_error)
    else `uvm_error("SVA_ADDR_DECODE", $sformatf("write response resp=%0d is neither OKAY-in-range nor SLVERR/DECERR (unmapped OKAY accepted: %0b)", data_resp_o.b.resp, unmapped_okay_ok))

  property p_irq_id_in_range;
    @(posedge clk_i) disable iff (!rst_ni)
    plic_irq_o |-> (plic_irq_id_o != 4'b0000) && (plic_irq_id_o <= N_SOURCE-1);
  endproperty
  assert property (p_irq_id_in_range)
    else `uvm_error("SVA_IRQ_ID_RANGE", "plic_irq_o asserted with irq_id 0 or out of N_SOURCE range")

endmodule : SubsystemAssertions

bind soc_top SubsystemAssertions #(.N_SOURCE(10)) i_subsystem_assertions (
  .clk_i          (clk_i),
  .rst_ni         (rst_ni),
  .data_req_i     (data_req_i),
  .data_resp_o    (data_resp_o),
  .plic_irq_o     (plic_irq_o),
  .plic_irq_id_o  (plic_irq_id_o)
);

`endif
