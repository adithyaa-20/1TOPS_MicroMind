`ifndef SUBSYSTEMBRIDGEASSERTIONS_INCLUDED_
`define SUBSYSTEMBRIDGEASSERTIONS_INCLUDED_
`include "uvm_macros.svh"

// Workbook 6.6: AXI-Lite slave side + APB side of the bridge, bound into peripheral_subsystem.
// a_vip_*  : check the master (VIP) driving the DUT. A failure there is a VIP issue.
// a_dut_*  : check what the DUT returns. A failure there is a design issue.
// a_gap_err is OFF by default. Run with +SVA_GAP_ERR to turn it on; it documents the gap finding.
`define BR_ASSERT(NAME, PROP) \
  NAME: assert property (@(posedge clk_i) disable iff (!rst_ni) PROP) \
    else `uvm_error(`"NAME`", `"NAME failed`")

module SubsystemBridgeAssertions
  import uvm_pkg::*;
(
  input logic        clk_i, rst_ni,
  input logic        aw_valid, aw_ready, w_valid, w_ready, b_valid, b_ready,
  input logic        ar_valid, ar_ready, r_valid, r_ready,
  input logic [31:0] aw_addr, w_data, ar_addr, r_data,
  input logic [1:0]  b_resp, r_resp,
  input logic        psel, penable, pready, pslverr, pwrite,
  input logic [31:0] paddr, pwdata,
  input logic [6:0]  sels
);
  bit gap_chk;
  initial gap_chk = $test$plusargs("SVA_GAP_ERR");

  // ---------------- APB side
  `BR_ASSERT(a_penable_needs_psel, penable |-> psel)
  `BR_ASSERT(a_setup_then_enable,  $rose(psel) |-> (!penable ##1 penable))
  `BR_ASSERT(a_access_stable,      (psel && penable && !pready) |=>
                                   (psel && penable && $stable(paddr) && $stable(pwrite) &&
                                    (!pwrite || $stable(pwdata))))
  `BR_ASSERT(a_enable_one_phase,   (penable && pready) |=> !penable)
  `BR_ASSERT(a_apb_ctrl_known,     psel |-> !$isunknown({paddr, pwrite, penable}))
  `BR_ASSERT(a_sel_onehot,         (psel && penable) |-> $onehot0(sels))

  // ---------------- AXI-Lite master side (VIP)
  `BR_ASSERT(a_vip_aw_stable, (aw_valid && !aw_ready) |=> (aw_valid && $stable(aw_addr)))
  `BR_ASSERT(a_vip_w_stable,  (w_valid  && !w_ready ) |=> (w_valid  && $stable(w_data)))
  `BR_ASSERT(a_vip_ar_stable, (ar_valid && !ar_ready) |=> (ar_valid && $stable(ar_addr)))

  // ---------------- AXI-Lite response side (DUT)
  `BR_ASSERT(a_dut_b_stable,  (b_valid && !b_ready) |=> (b_valid && $stable(b_resp)))
  `BR_ASSERT(a_dut_r_stable,  (r_valid && !r_ready) |=> (r_valid && $stable(r_data) && $stable(r_resp)))
  `BR_ASSERT(a_dut_b_known,   b_valid |-> !$isunknown(b_resp))
  `BR_ASSERT(a_dut_r_known,   r_valid |-> !$isunknown({r_data, r_resp}))

  // ---------------- gap finding (6.6 BR-05 / 6.7): access that matches no peripheral must error
  a_gap_err: assert property (@(posedge clk_i) disable iff (!rst_ni)
      (gap_chk && psel && penable && pready && !(|sels)) |-> pslverr)
    else `uvm_error("a_gap_err", "access to unmapped gap completed without pslverr")

  // ---------------- cover
  c_gap_access : cover property (@(posedge clk_i) disable iff (!rst_ni) psel && penable && pready && !(|sels));
  c_slverr     : cover property (@(posedge clk_i) disable iff (!rst_ni) psel && penable && pready && pslverr);
  c_wr_done    : cover property (@(posedge clk_i) disable iff (!rst_ni) psel && penable && pready &&  pwrite);
  c_rd_done    : cover property (@(posedge clk_i) disable iff (!rst_ni) psel && penable && pready && !pwrite);
  c_wait_state : cover property (@(posedge clk_i) disable iff (!rst_ni) psel && penable && !pready);
endmodule : SubsystemBridgeAssertions

`undef BR_ASSERT

bind peripheral_subsystem SubsystemBridgeAssertions i_bridge_sva (
  .clk_i(clk_i), .rst_ni(rst_ni),
  .aw_valid(axi_req_i.aw_valid), .aw_ready(axi_resp_o.aw_ready), .aw_addr(axi_req_i.aw.addr),
  .w_valid (axi_req_i.w_valid),  .w_ready (axi_resp_o.w_ready),  .w_data (axi_req_i.w.data),
  .b_valid (axi_resp_o.b_valid), .b_ready (axi_req_i.b_ready),   .b_resp (axi_resp_o.b.resp),
  .ar_valid(axi_req_i.ar_valid), .ar_ready(axi_resp_o.ar_ready), .ar_addr(axi_req_i.ar.addr),
  .r_valid (axi_resp_o.r_valid), .r_ready (axi_req_i.r_ready),
  .r_data  (axi_resp_o.r.data),  .r_resp  (axi_resp_o.r.resp),
  .psel(apb_psel), .penable(apb_penable), .pready(apb_pready), .pslverr(apb_pslverr),
  .pwrite(apb_pwrite), .paddr(apb_paddr), .pwdata(apb_pwdata),
  .sels({sel_uart, sel_gpio, sel_spi, sel_i2c, sel_timer, sel_plic, sel_clint})
);

`endif
