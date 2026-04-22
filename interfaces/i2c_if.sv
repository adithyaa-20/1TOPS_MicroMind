interface i2c_if (input logic clk, rst_n);

    logic scl_pad_i;
    logic sda_pad_i;
    logic scl_pad_o;
    logic scl_padoen_o;
    logic sda_pad_o;
    logic sda_padoen_o;
    logic interrupt_o;

    clocking drv_cb @(negedge clk);
        default input #0 output #1;
        input  rst_n;
        output scl_pad_i, sda_pad_i;
        input  scl_pad_o, scl_padoen_o;
        input  sda_pad_o, sda_padoen_o;
        input  interrupt_o;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #0;
        input rst_n;
        input scl_pad_i, sda_pad_i;
        input scl_pad_o, scl_padoen_o;
        input sda_pad_o, sda_padoen_o;
        input interrupt_o;
    endclocking

endinterface
