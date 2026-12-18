// 6.6: every write leaving the AXI-Lite to APB bridge must keep its WSTRB and WDATA.
module SubsystemStrbChecker (
  input logic clk_i, input logic rst_ni,
  input logic w_hs, input logic [3:0] wstrb, input logic [31:0] wdata,
  input logic pop, input logic on_apb,
  input logic [3:0] pstrb, input logic [31:0] pwdata
);
  logic [35:0] q[$];
  logic [35:0] exp_w;
  int unsigned n_checked, n_partial, n_err;

  always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) q.delete();
    else begin
      if (w_hs === 1'b1) q.push_back({wstrb, wdata});
      if (pop === 1'b1) begin
        if (q.size() == 0) begin
          n_err++;
          $error("STRB_CHECK: write finished but never accepted on AXI");
        end else begin
          exp_w = q.pop_front();
          if (on_apb === 1'b1) begin
            n_checked++;
            if (exp_w[35:32] != 4'hF) n_partial++;
            assert ({pstrb, pwdata} === exp_w) else begin
              n_err++;
              $error("STRB_CHECK: AXI strb=%b data=%08h, APB strb=%b data=%08h",
                     exp_w[35:32], exp_w[31:0], pstrb, pwdata);
            end
          end
        end
      end
    end
  end

  final $display("STRB_CHECK_SUM: writes=%0d partial=%0d errors=%0d", n_checked, n_partial, n_err);
endmodule

bind axi_lite_to_apb SubsystemStrbChecker u_strb_chk (
  .clk_i  (clk_i),
  .rst_ni (rst_ni),
  .w_hs   (axi_lite_req_i.w_valid & axi_lite_resp_o.w_ready),
  .wstrb  (axi_lite_req_i.w.strb),
  .wdata  (axi_lite_req_i.w.data),
  .pop    (apb_req_valid & apb_req_ready & apb_req.write),
  .on_apb (apb_req_o[apb_sel_idx].psel & apb_req_o[apb_sel_idx].penable),
  .pstrb  (apb_req_o[apb_sel_idx].pstrb),
  .pwdata (apb_req_o[apb_sel_idx].pwdata)
);
