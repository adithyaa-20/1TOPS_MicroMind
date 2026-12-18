`ifndef PIN_IF_INCLUDED_
`define PIN_IF_INCLUDED_
// Testbench-driven peripheral pins: sequences drive gpio_in and read gpio_out through config_db.
interface pin_if;
  logic [31:0] gpio_in;
  logic [31:0] gpio_out;
  initial gpio_in = '0;
endinterface : pin_if
`endif
