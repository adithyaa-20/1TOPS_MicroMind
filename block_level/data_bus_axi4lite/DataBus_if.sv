//=============================================================
// DataBus_if.sv
// Interface wrapping the DataBus_AXI4Lite DUT boundary:
//   - CPU/request side (mem_r, mem_wr, funct3, alu_result, rd2)
//   - DUT->CPU results (load_data, stall_d, load_fault, store_fault)
//   - AXI4-Lite AR/R/AW/W/B channels (DUT is the master, this
//     interface's "AXI side" signals are driven by the TB acting
//     as the AXI subordinate)
//   - A backdoor probe/force path for the internal FSM `state`
//     register, wired up in tb_top, used for CG01 state coverage
//     and the illegal-state-recovery tests (TC_DIR_17 / TC_ILL_03).
//=============================================================

`ifndef DATABUS_IF_SV
`define DATABUS_IF_SV

interface DataBus_if;

    logic        clk;
    logic        rst_n;

    //---------------------------------------------------------
    // CPU Interface
    //---------------------------------------------------------
    logic        mem_r;
    logic        mem_wr;
    logic [2:0]  funct3;
    logic [31:0] alu_result;
    logic [31:0] rd2;

    logic [31:0] load_data;
    logic        stall_d;
    logic        load_fault;
    logic        store_fault;

    //---------------------------------------------------------
    // AXI4-Lite Read Address Channel
    //---------------------------------------------------------
    logic [31:0] axi_araddr;
    logic        axi_arvalid;
    logic        axi_arready;

    //---------------------------------------------------------
    // AXI4-Lite Read Data Channel
    //---------------------------------------------------------
    logic [31:0] axi_rdata;
    logic [1:0]  axi_rresp;
    logic        axi_rvalid;
    logic        axi_rready;

    //---------------------------------------------------------
    // AXI4-Lite Write Address Channel
    //---------------------------------------------------------
    logic [31:0] axi_awaddr;
    logic        axi_awvalid;
    logic        axi_awready;

    //---------------------------------------------------------
    // AXI4-Lite Write Data Channel
    //---------------------------------------------------------
    logic [31:0] axi_wdata;
    logic [3:0]  axi_wstrb;
    logic        axi_wvalid;
    logic        axi_wready;

    //---------------------------------------------------------
    // AXI4-Lite Write Response Channel
    //---------------------------------------------------------
    logic [1:0]  axi_bresp;
    logic        axi_bvalid;
    logic        axi_bready;

    //---------------------------------------------------------
    // Backdoor FSM-state probe / force (wired up in tb_top)
    //---------------------------------------------------------
    logic [2:0]  dut_state;        // continuous probe of DUT.state
    logic        force_state_en;   // level: 1 = force dut_state to force_state_val
    logic [2:0]  force_state_val;

    //---------------------------------------------------------
    // Driver clocking block
    //---------------------------------------------------------
    clocking drv_cb @(posedge clk);
        default input #1step output #1;
        output mem_r, mem_wr, funct3, alu_result, rd2;
        output axi_arready, axi_rdata, axi_rresp, axi_rvalid;
        output axi_awready, axi_wready, axi_bresp, axi_bvalid;
        input  load_data, stall_d, load_fault, store_fault;
        input  axi_araddr, axi_arvalid;
        input  axi_awaddr, axi_awvalid;
        input  axi_wdata, axi_wstrb, axi_wvalid;
        input  axi_rready, axi_bready;
        input  dut_state;
    endclocking

    //---------------------------------------------------------
    // Monitor clocking block (passive)
    //---------------------------------------------------------
    clocking mon_cb @(posedge clk);
        default input #1step;
        input mem_r, mem_wr, funct3, alu_result, rd2;
        input load_data, stall_d, load_fault, store_fault;
        input axi_araddr, axi_arvalid, axi_arready;
        input axi_rdata, axi_rresp, axi_rvalid, axi_rready;
        input axi_awaddr, axi_awvalid, axi_awready;
        input axi_wdata, axi_wstrb, axi_wvalid, axi_wready;
        input axi_bresp, axi_bvalid, axi_bready;
        input dut_state;
    endclocking

    modport DRIVER  (clocking drv_cb);
    modport MONITOR (clocking mon_cb);

endinterface

`endif // DATABUS_IF_SV
