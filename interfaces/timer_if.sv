interface timer_if (input logic clk, rst_n);

    parameter int TIMER_CNT = 2;

    logic [(TIMER_CNT * 2)-1:0] irq_o;

    clocking drv_cb @(negedge clk);
        default input #0 output #1;
        input rst_n;
        input irq_o;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #0;
        input rst_n;
        input irq_o;
    endclocking

endinterface
