`ifndef ALUUNIT_IF_SV
`define ALUUNIT_IF_SV

interface AluUnit_if #(parameter WIDTH = 32, parameter CTRL_WIDTH = 6) (input logic clk);

    // ---- DUT ports --------------------------------------------------------
    logic [WIDTH-1:0]      data_1;
    logic [WIDTH-1:0]      data_2;
    logic [CTRL_WIDTH-1:0] alu_ctrl;
    logic [WIDTH-1:0]      alu_result;
    logic                  branch_taken;

    // ---- TB-only qualifier (not connected to the DUT) ---------------------
    // High while the driver is presenting a transaction; lets the monitor
    // sample exactly once per driven item.
    logic                  txn_valid;

    // ---- Clocking block - driver (@ posedge) ------------------------------
    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output data_1;
        output data_2;
        output alu_ctrl;
        output txn_valid;
    endclocking

    // ---- Clocking block - monitor (@ posedge) -----------------------------
    clocking monitor_cb @(posedge clk);
        default input #1;
        input data_1;
        input data_2;
        input alu_ctrl;
        input alu_result;
        input branch_taken;
        input txn_valid;
    endclocking

    // ---- Modports ---------------------------------------------------------
    modport DRIVER  (clocking driver_cb,  input clk);
    modport MONITOR (clocking monitor_cb, input clk);

endinterface

`endif // ALUUNIT_IF_SV
