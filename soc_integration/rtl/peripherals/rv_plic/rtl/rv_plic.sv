// Copyright lowRISC contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0
//
// RISC-V Platform-Level Interrupt Controller compliant INTC
//
//   Current version doesn't support MSI interrupt but it is easy to add
//   the feature. Create one external register and connect qe signal to the
//   gateway module (as edge-triggered)
//
//   Consider to set MAX_PRIO as small number as possible. It is main factor
//   of area increase if edge-triggered counter isn't implemented.
//
// verilog parameter
//   N_SOURCE: Number of interrupt sources
//   N_TARGET: Number of interrupt targets (#receptor)
//   MAX_PRIO: Maximum value of interrupt priority
//   SRCW:     Do not specify this parameter. It is bit width to cover MAX_ID+1

module rv_plic #(
  parameter type reg_req_t = logic,
  parameter type reg_rsp_t = logic,
  parameter int N_SOURCE    = 32,
  parameter int N_TARGET    = 1,
  parameter int MAX_PRIO    = 7,
  parameter     FIND_MAX    = "SEQUENTIAL", // SEQUENTIAL | MATRIX

  // Local param (Do not change this through parameter)
  parameter int SRCW        = $clog2(N_SOURCE+1)
) (
  input     clk_i,
  input     rst_ni,

  // Bus Interface (device)
  input  reg_req_t reg_req_i,
  output reg_rsp_t reg_rsp_o,

  // Interrupt Sources
  input [N_SOURCE-1:0] intr_src_i,

  // Interrupt notification to targets
  output            irq_o    [N_TARGET],
  output [SRCW-1:0] irq_id_o [N_TARGET]
);

import rv_plic_reg_pkg::*;

rv_plic_reg2hw_t reg2hw;
rv_plic_hw2reg_t hw2reg;

localparam PRIOW = $clog2(MAX_PRIO+1);

logic [N_SOURCE-1:0] le; // 0:level 1:edge
logic [N_SOURCE-1:0] ip;

logic [N_SOURCE-1:0] ie [N_TARGET];

logic [N_TARGET-1:0] claim_re; // Target read indicator
logic [SRCW-1:0]     claim_id [N_TARGET];
logic [N_SOURCE-1:0] claim ; // Converted from claim_re/claim_id

logic [N_TARGET-1:0] complete_we; // Target write indicator
logic [SRCW-1:0]     complete_id [N_TARGET];
logic [N_SOURCE-1:0] complete ; // Converted from complete_re/complete_id

logic [SRCW-1:0]     cc_id [N_TARGET]; // Write ID

logic [N_SOURCE-1:0][PRIOW-1:0] prio;

logic [PRIOW-1:0] threshold [N_TARGET];

// Glue logic between rv_plic_reg_top and others
assign cc_id = irq_id_o;

always_comb begin
  claim = '0;
  for (int i = 0 ; i < N_TARGET ; i++) begin
    if (claim_re[i] && claim_id[i] != '0) claim[claim_id[i]] = 1'b1;
  end
end
always_comb begin
  complete = '0;
  for (int i = 0 ; i < N_TARGET ; i++) begin
    if (complete_we[i] && complete_id[i] != '0) complete[complete_id[i]] = 1'b1;
  end
end

`ifndef VERILATOR
//sequence pulse_seq (sig);
//  sig ##1 ~sig;
//endsequence

property pulse_prop (sig);
  @(posedge clk_i)
    sig |=> ##1 ~sig;
endproperty

//claim_pulse_assert:    assert property (pulse_prop(claim_re[i]));
//complete_pulse_assert: assert property (pulse_prop(complete_we[i]));
onehot0_claim_assert:    assert property (
  @(posedge clk_i) disable iff (!rst_ni)
    $onehot0(claim_re)
);
onehot0_complete_assert: assert property (
  @(posedge clk_i) disable iff (!rst_ni)
    $onehot0(complete_we)
);
`endif // VERILATOR

//pragma translate_off
if(SRCW != $clog2(N_SOURCE+1)) $fatal("SRCW shouldn't be modified");
//pragma translate_on

////////////////////////////////////////////////////////////////////////////////
// PRIORITY : Need to connect manually
assign prio[ 0] = reg2hw.prio0.q;
assign prio[ 1] = reg2hw.prio1.q;
assign prio[ 2] = reg2hw.prio2.q;
assign prio[ 3] = reg2hw.prio3.q;
assign prio[ 4] = reg2hw.prio4.q;
assign prio[ 5] = reg2hw.prio5.q;
assign prio[ 6] = reg2hw.prio6.q;
assign prio[ 7] = reg2hw.prio7.q;
assign prio[ 8] = reg2hw.prio8.q;
assign prio[ 9] = reg2hw.prio9.q;
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
// Interrupt Enable : Need to connect manually
assign ie[0][ 0] = reg2hw.ie0[0].q;
assign ie[0][ 1] = reg2hw.ie0[1].q;
assign ie[0][ 2] = reg2hw.ie0[2].q;
assign ie[0][ 3] = reg2hw.ie0[3].q;
assign ie[0][ 4] = reg2hw.ie0[4].q;
assign ie[0][ 5] = reg2hw.ie0[5].q;
assign ie[0][ 6] = reg2hw.ie0[6].q;
assign ie[0][ 7] = reg2hw.ie0[7].q;
assign ie[0][ 8] = reg2hw.ie0[8].q;
assign ie[0][ 9] = reg2hw.ie0[9].q;
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
// THRESHOLD : Need to connect manually
assign threshold[0] = reg2hw.threshold0.q;
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
// CC : Need to connect manually
assign claim_re[0] = reg2hw.cc0.re;
assign claim_id[0] = irq_id_o[0];
assign complete_we[0] = reg2hw.cc0.qe;
assign complete_id[0] = reg2hw.cc0.q;

assign hw2reg.cc0.d  = cc_id[0];
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
// IP : Need to connect manually
assign hw2reg.ip[0].de = 1'b1; // Always write
assign hw2reg.ip[1].de = 1'b1; // Always write
assign hw2reg.ip[2].de = 1'b1; // Always write
assign hw2reg.ip[3].de = 1'b1; // Always write
assign hw2reg.ip[4].de = 1'b1; // Always write
assign hw2reg.ip[5].de = 1'b1; // Always write
assign hw2reg.ip[6].de = 1'b1; // Always write
assign hw2reg.ip[7].de = 1'b1; // Always write
assign hw2reg.ip[8].de = 1'b1; // Always write
assign hw2reg.ip[9].de = 1'b1; // Always write
assign hw2reg.ip[0].d  = ip[0];
assign hw2reg.ip[1].d  = ip[1];
assign hw2reg.ip[2].d  = ip[2];
assign hw2reg.ip[3].d  = ip[3];
assign hw2reg.ip[4].d  = ip[4];
assign hw2reg.ip[5].d  = ip[5];
assign hw2reg.ip[6].d  = ip[6];
assign hw2reg.ip[7].d  = ip[7];
assign hw2reg.ip[8].d  = ip[8];
assign hw2reg.ip[9].d  = ip[9];
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
// LE : Need to connect manually
assign le[0] = reg2hw.le[0].q;
assign le[1] = reg2hw.le[1].q;
assign le[2] = reg2hw.le[2].q;
assign le[3] = reg2hw.le[3].q;
assign le[4] = reg2hw.le[4].q;
assign le[5] = reg2hw.le[5].q;
assign le[6] = reg2hw.le[6].q;
assign le[7] = reg2hw.le[7].q;
assign le[8] = reg2hw.le[8].q;
assign le[9] = reg2hw.le[9].q;
//------------------------------------------------------------------------------

// Gateways
rv_plic_gateway #(
  .N_SOURCE (N_SOURCE)
) u_gateway (
  .clk_i,
  .rst_ni,

  .src (intr_src_i),
  .le,

  .claim,
  .complete,

  .ip
);


// Target interrupt notification
for (genvar i = 0 ; i < N_TARGET ; i++) begin : gen_target
  rv_plic_target #(
    .N_SOURCE (N_SOURCE),
    .MAX_PRIO (MAX_PRIO),
    .ALGORITHM(FIND_MAX)
  ) u_target (
    .clk_i,
    .rst_ni,

    .ip,
    .ie        (ie[i]),

    .prio,
    .threshold (threshold[i]),

    .irq       (irq_o[i]),
    .irq_id    (irq_id_o[i])

  );
end

// Register interface
//  Limitation of register tool prevents the module from having flexibility to parameters
//  So, signals are manually tied at the top.
rv_plic_reg_top #(
  .reg_req_t (reg_req_t),
  .reg_rsp_t (reg_rsp_t)
) u_reg (
  .clk_i,
  .rst_ni,

  .reg_req_i,
  .reg_rsp_o,

  .reg2hw,
  .hw2reg,

  .devmode_i  (1'b1)
);

endmodule

