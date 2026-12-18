interface uartpin_if;
  logic        clk, rst_n, tx;
  logic        rx = 1'b1;
  logic        b_done, r_done;
  logic [1:0]  b_resp, r_resp;
  logic [31:0] r_data;
  int          b_count = 0, r_count = 0;
  logic [1:0]  last_bresp, last_rresp;
  logic [31:0] last_rdata;

  always @(posedge clk) if (rst_n === 1'b1) begin
    if (b_done === 1'b1) begin last_bresp <= b_resp; b_count <= b_count + 1; end
    if (r_done === 1'b1) begin last_rresp <= r_resp; last_rdata <= r_data; r_count <= r_count + 1; end
  end
endinterface
