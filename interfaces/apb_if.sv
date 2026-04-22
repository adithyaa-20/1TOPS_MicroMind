interface apb_if(input clk,rst_n);
        logic [31:0] PADDR;
        logic PSEL,PENABLE,PWRITE;
        logic [31:0] PWDATA;
        logic [31:0] PRDATA;
        logic PREADY,PSLVERR;


        clocking drv_cb@(negedge clk);
                default input #0 output #1;
                input rst_n;
                output PADDR;
                output PSEL,PENABLE,PWRITE,PWDATA;
                input PREADY,PRDATA,PSLVERR;
        endclocking

        clocking mon_cb@(posedge clk);
                default input#0;
                input rst_n;
                input PADDR;
                input PSEL,PENABLE,PWRITE,PWDATA;
                input PREADY,PRDATA,PSLVERR;
        endclocking
endinterface
