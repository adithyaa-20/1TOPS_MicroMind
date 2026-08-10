// =====================================================================
// axi_lite_if.sv
// AXI-Lite interface for the UVM master agent driving soc_nocore's
// data_req_i / data_resp_o ports.
//
// Field names follow standard AXI-Lite channel signals. If your
// core_memory_pkg axi_lite_req_t/resp_t use different field names,
// update the assign statements in hdl_top.sv only — this interface
// itself stays protocol-generic.
// =====================================================================

interface axi_lite_if #(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned DATA_WIDTH = 32
)(
    input logic clk_i,
    input logic rst_ni
);

    // Write address channel
    logic [ADDR_WIDTH-1:0]     awaddr;
    logic                      awvalid;
    logic                      awready;

    // Write data channel
    logic [DATA_WIDTH-1:0]     wdata;
    logic [(DATA_WIDTH/8)-1:0] wstrb;
    logic                      wvalid;
    logic                      wready;

    // Write response channel
    logic [1:0]                bresp;
    logic                      bvalid;
    logic                      bready;

    // Read address channel
    logic [ADDR_WIDTH-1:0]     araddr;
    logic                      arvalid;
    logic                      arready;

    // Read data channel
    logic [DATA_WIDTH-1:0]     rdata;
    logic [1:0]                rresp;
    logic                      rvalid;
    logic                      rready;

    // ------------------------------------------------------------
    // Driver clocking block — used by the UVM driver
    // ------------------------------------------------------------
    clocking drv_cb @(posedge clk_i);
        output awaddr, awvalid, wdata, wstrb, wvalid, bready;
        output araddr, arvalid, rready;
        input  awready, wready, bresp, bvalid;
        input  arready, rdata, rresp, rvalid;
    endclocking

    // ------------------------------------------------------------
    // Monitor clocking block — passive, samples everything
    // ------------------------------------------------------------
    clocking mon_cb @(posedge clk_i);
        input awaddr, awvalid, awready;
        input wdata, wstrb, wvalid, wready;
        input bresp, bvalid, bready;
        input araddr, arvalid, arready;
        input rdata, rresp, rvalid, rready;
    endclocking

    modport drv_mp (clocking drv_cb, input clk_i, rst_ni);
    modport mon_mp (clocking mon_cb, input clk_i, rst_ni);

endinterface
