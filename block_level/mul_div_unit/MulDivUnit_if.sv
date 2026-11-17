interface MulDivUnit_if (input logic clk);

    logic        rst_n;       // active-LOW reset
    logic [5:0]  alu_ctrl;
    logic [31:0] rd_1;
    logic [31:0] rd_2;
    logic [31:0] md_result;
    logic        md_busy;
    logic        md_req;      // NEW: combinational "op wants to start"

    initial begin
        rst_n    = 1'b0;
        alu_ctrl = '0;
        rd_1     = '0;
        rd_2     = '0;
    end

    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output rst_n;
        output alu_ctrl;
        output rd_1;
        output rd_2;
        input  md_result;
        input  md_busy;
        input  md_req;         // NEW
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1;
        input rst_n;
        input alu_ctrl;
        input rd_1;
        input rd_2;
        input md_result;
        input md_busy;
        input md_req;          // NEW
    endclocking

    modport DRIVER  (clocking driver_cb,  input clk);
    modport MONITOR (clocking monitor_cb, input clk);

endinterface
