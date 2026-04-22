interface uart_intf(input logic clk,rst_n);
        logic SIN,CTSN,DSRN,RIN,DCDN;
        logic SOUT,INT, OUT1N, OUT2N, RTSN, DTRN;

        clocking drv_cb@(negedge clk);
                default input #0 output #1;
                input rst_n;
                output SIN,CTSN,DSRN,RIN,DCDN;
                input SOUT,INT, OUT1N, OUT2N, RTSN, DTRN;
        endclocking

        clocking mon_cb@(posedge clk);
                default input #0;
                 input rst_n;
                 input SIN,CTSN,DSRN,RIN,DCDN;
                 input SOUT,INT, OUT1N, OUT2N, RTSN, DTRN;
        endclocking

endinterface
