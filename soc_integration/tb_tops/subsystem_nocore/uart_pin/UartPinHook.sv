module UartPinHook;
  import uvm_pkg::*;
  import SubsystemUartPinPkg::*;

  uartpin_if u();

  assign u.clk    = SubsystemHdlTop.dut.clk_i;
  assign u.rst_n  = SubsystemHdlTop.dut.rst_ni;
  assign u.tx     = SubsystemHdlTop.dut.uart_tx_o;
  assign u.b_done = SubsystemHdlTop.dut.data_resp_o.b_valid & SubsystemHdlTop.dut.data_req_i.b_ready;
  assign u.r_done = SubsystemHdlTop.dut.data_resp_o.r_valid & SubsystemHdlTop.dut.data_req_i.r_ready;
  assign u.b_resp = SubsystemHdlTop.dut.data_resp_o.b.resp;
  assign u.r_resp = SubsystemHdlTop.dut.data_resp_o.r.resp;
  assign u.r_data = SubsystemHdlTop.dut.data_resp_o.r.data;

  initial begin
    if ($test$plusargs("PIN_HOOKS")) force SubsystemHdlTop.dut.uart_rx_i = u.rx;
    uvm_config_db#(virtual uartpin_if)::set(null, "*", "uartpin_vif", u);
  end
endmodule
