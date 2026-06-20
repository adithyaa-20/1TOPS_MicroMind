// ============================================================
// muldiv_if.sv — SystemVerilog Interface for MulDivUnit
// ============================================================
`ifndef MULDIV_IF_SV
`define MULDIV_IF_SV

interface muldiv_if (input logic clk);

    // --------------------------------------------------------
    // DUT Ports
    // --------------------------------------------------------
    logic        rst_n;          // Active-HIGH in RTL (called rst_n here, drives rst on DUT)
    logic [5:0]  alu_ctrl;
    logic [31:0] rd_1;
    logic [31:0] rd_2;
    logic [31:0] md_result;
    logic        md_busy;

    // --------------------------------------------------------
    // Driver Clocking Block — drives inputs, samples outputs
    // --------------------------------------------------------
    clocking drv_cb @(posedge clk);
        default input  #1step;
        default output #1;
        output rst_n;
        output alu_ctrl;
        output rd_1;
        output rd_2;
        input  md_result;
        input  md_busy;
    endclocking

    // --------------------------------------------------------
    // Monitor Clocking Block — samples every cycle
    // --------------------------------------------------------
    clocking mon_cb @(posedge clk);
        default input #1step;
        input rst_n;
        input alu_ctrl;
        input rd_1;
        input rd_2;
        input md_result;
        input md_busy;
    endclocking

    // --------------------------------------------------------
    // Modport Declarations
    // --------------------------------------------------------
    modport DUT_MP  (input clk, input rst_n, input alu_ctrl, input rd_1, input rd_2,
                     output md_result, output md_busy);
    modport DRV_MP  (clocking drv_cb, input clk);
    modport MON_MP  (clocking mon_cb, input clk);

endinterface : muldiv_if

`endif // MULDIV_IF_SV
