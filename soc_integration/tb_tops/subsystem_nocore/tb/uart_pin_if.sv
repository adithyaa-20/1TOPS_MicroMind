// UART pins: tx comes from the DUT, rx is driven into it (idle high).
interface uart_pin_if (input logic clk, input logic rst_n);
  logic tx;
  logic rx = 1'b1;
  a_tx_known: assert property (@(posedge clk) disable iff (!rst_n) !$isunknown(tx));
endinterface
