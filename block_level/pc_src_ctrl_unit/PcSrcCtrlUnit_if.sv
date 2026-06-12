`ifndef PCSRCCTRLUNIT_IF_SV
`define PCSRCCTRLUNIT_IF_SV

interface PcSrcCtrlUnit_if (input logic clk);

    logic [6:0] op_code_ie;
    logic       branch_taken;
    logic       trap_taken;
    logic       inst_decoder_mret;
    logic [2:0] pc_src;

    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output op_code_ie;
        output branch_taken;
        output trap_taken;
        output inst_decoder_mret;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1;
        input op_code_ie;
        input branch_taken;
        input trap_taken;
        input inst_decoder_mret;
        input pc_src;
    endclocking

    modport DRIVER  (clocking driver_cb);
    modport MONITOR (clocking monitor_cb);

endinterface

`endif
