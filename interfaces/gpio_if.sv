interface gpio_if (input logic clk, rst_n);

    parameter int NrGPIOs = 32;

    logic [NrGPIOs-1:0] gpio_in;
    logic [NrGPIOs-1:0] gpio_out;
    logic [NrGPIOs-1:0] gpio_tx_en_o;
    logic [NrGPIOs-1:0] gpio_in_sync_o;
    logic               global_interrupt_o;
    logic [NrGPIOs-1:0] pin_level_interrupts_o;

    clocking drv_cb @(negedge clk);
        default input #0 output #1;
        input  rst_n;
        output gpio_in;
        input  gpio_out, gpio_tx_en_o;
        input  gpio_in_sync_o;
        input  global_interrupt_o;
        input  pin_level_interrupts_o;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #0;
        input rst_n;
        input gpio_in;
        input gpio_out, gpio_tx_en_o;
        input gpio_in_sync_o;
        input global_interrupt_o;
        input pin_level_interrupts_o;
    endclocking

endinterface
