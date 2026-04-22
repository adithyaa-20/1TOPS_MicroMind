interface spi_if (input logic clk, rst_n);

    logic        spi_clk;
    logic        spi_csn0, spi_csn1, spi_csn2, spi_csn3;
    logic [1:0]  spi_mode;
    logic        spi_sdo0, spi_sdo1, spi_sdo2, spi_sdo3;
    logic [1:0]  events_o;
    logic        spi_sdi0, spi_sdi1, spi_sdi2, spi_sdi3;

    clocking drv_cb @(negedge clk);
        default input #0 output #1;
        input  rst_n;
        output spi_sdi0, spi_sdi1, spi_sdi2, spi_sdi3;
        input  spi_clk;
        input  spi_csn0, spi_csn1, spi_csn2, spi_csn3;
        input  spi_mode;
        input  spi_sdo0, spi_sdo1, spi_sdo2, spi_sdo3;
        input  events_o;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #0;
        input rst_n;
        input spi_sdi0, spi_sdi1, spi_sdi2, spi_sdi3;
        input spi_clk;
        input spi_csn0, spi_csn1, spi_csn2, spi_csn3;
        input spi_mode;
        input spi_sdo0, spi_sdo1, spi_sdo2, spi_sdo3;
        input events_o;
    endclocking

endinterface
