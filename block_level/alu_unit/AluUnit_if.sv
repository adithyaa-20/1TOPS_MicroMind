`ifndef ALUUNIT_IF_SV
`define ALUUNIT_IF_SV

interface AluUnit_if #(parameter WIDTH = 32) (input logic clk);

    // ─── DUT ports ────────────────────────────────────────────────────────────
    logic [WIDTH-1:0] data_1;
    logic [WIDTH-1:0] data_2;
    logic [5:0]       alu_ctrl;
    logic [WIDTH-1:0] alu_result;
    logic             branch_taken;
    logic             misalign_load;   // ADD
    logic             misalign_store;  // ADD
    // ─── Clocking block – driver (@ posedge) ─────────────────────────────────
    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output data_1;
        output data_2;
        output alu_ctrl;
    endclocking

    // ─── Clocking block – monitor (@ posedge) ────────────────────────────────
    clocking monitor_cb @(posedge clk);
        default input #1;
        input data_1;
        input data_2;
        input alu_ctrl;
        input alu_result;
        input branch_taken;
	input misalign_load;    // ADD
        input misalign_store;   // ADD
    endclocking

    // ─── Modports ────────────────────────────────────────────────────────────
    modport DRIVER  (clocking driver_cb,  input clk);
    modport MONITOR (clocking monitor_cb, input clk);

endinterface

`endif // ALUUNIT_IF_SV
