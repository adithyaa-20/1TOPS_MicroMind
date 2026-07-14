`ifndef PC_IF_SV
`define PC_IF_SV

interface Pc_if (
    input wire clk
);

    // Reset
    logic                        rst_n;

    // Control signals
    logic [`PC_SRC_WIDTH-1:0]    pc_src;
    logic                        pc_freeze;
    logic                        buffer_full;

    // Candidate next PC values
    logic [`PC_WIDTH-1:0]        pc_target;
    logic [`PC_WIDTH-1:0]        jalr_pc;
    logic [`PC_WIDTH-1:0]        mret_pc;
    logic [`PC_WIDTH-1:0]        trap_pc;

    // DUT outputs
    logic [`PC_WIDTH-1:0]        pc_current;
    logic [`PC_WIDTH-1:0]        pc_next_in;

    // Drive known values from t=0 so no X-window exists before the
    // driver's first clocking-block write lands
    initial begin
        rst_n       = 1'b0;
        pc_src      = '0;
        pc_freeze   = 1'b0;
        buffer_full = 1'b0;
        pc_target   = '0;
        jalr_pc     = '0;
        mret_pc     = '0;
        trap_pc     = '0;
    end

    // Driver clocking block
    clocking drv_cb @(posedge clk);
        output rst_n, pc_src, pc_freeze, buffer_full,
               pc_target, jalr_pc, mret_pc, trap_pc;
        input  pc_current, pc_next_in;
    endclocking

    // Monitor clocking block
    clocking mon_cb @(posedge clk);
        input rst_n, pc_src, pc_freeze, buffer_full,
              pc_target, jalr_pc, mret_pc, trap_pc,
              pc_current, pc_next_in;
    endclocking

    modport DRIVER (clocking drv_cb, input clk);
    modport MONITOR (clocking mon_cb, input clk);

endinterface

`endif
