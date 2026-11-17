`ifndef DATABUS_AXI4LITE_IF_SV
`define DATABUS_AXI4LITE_IF_SV
//=================================================================
// DataBus_AXI4Lite_if
// Single interface covering both agents:
//   Agent 2 (req)     : mem_r, mem_wr, funct3, alu_result, rd2
//                       + load_data/stall_d/load_fault/store_fault
//   Agent 1 (axi_sd)  : full AXI4-Lite master port (AR/R/AW/W/B)
// fsm_state is a whitebox probe (driven from tb_top via a
// hierarchical reference to dut.state) used only by the
// functional coverage collector for CG01/CG02 FSM crosses.
//=================================================================
interface DataBus_AXI4Lite_if(input logic clk, input logic rst_n);
    // ---------------- Request / datapath side ----------------
    logic         mem_r;
    logic         mem_wr;
    logic [2:0]   funct3;
    logic [31:0]  alu_result;
    logic [31:0]  rd2;
    logic [31:0]  load_data;
    logic         stall_d;
    logic         load_fault;
    logic         store_fault;
    logic         misalign_load;
    logic         misalign_store;
    // ---------------- AXI4-Lite Read Address Channel ----------
    logic [31:0]  axi_araddr;
    logic         axi_arvalid;
    logic         axi_arready;
    // ---------------- AXI4-Lite Read Data Channel -------------
    logic [31:0]  axi_rdata;
    logic [1:0]   axi_rresp;
    logic         axi_rvalid;
    logic         axi_rready;
    // ---------------- AXI4-Lite Write Address Channel ---------
    logic [31:0]  axi_awaddr;
    logic         axi_awvalid;
    logic         axi_awready;
    // ---------------- AXI4-Lite Write Data Channel -------------
    logic [31:0]  axi_wdata;
    logic [3:0]   axi_wstrb;
    logic         axi_wvalid;
    logic         axi_wready;
    // ---------------- AXI4-Lite Write Response Channel ---------
    logic [1:0]   axi_bresp;
    logic         axi_bvalid;
    logic         axi_bready;
    // ---------------- Whitebox FSM probe (coverage only) -------
    logic [2:0]   fsm_state;
    // ---------------- Whitebox just_completed probe (monitor use) ----
    logic         just_completed;

    clocking cb @(posedge clk);
        default input #1step output #1step;
        // req driver drives these
        output mem_r, mem_wr, funct3, alu_result, rd2;
        // axi_sd driver drives these
        output axi_arready, axi_rdata, axi_rresp, axi_rvalid;
        output axi_awready, axi_wready, axi_bresp, axi_bvalid;
        // DUT-driven, sampled by monitors / driver back-pressure checks
        input  load_data, stall_d, load_fault, store_fault;
        input  misalign_load, misalign_store;
        input  axi_araddr, axi_arvalid;
        input  axi_awaddr, axi_awvalid;
        input  axi_wdata, axi_wstrb, axi_wvalid;
        input  axi_rready, axi_bready;
        input  fsm_state;
        input  just_completed;
    endclocking

    // Monitor-only clocking block: read-only view of every signal
    // (monitors never drive, so everything here is input)
    clocking mon_cb @(posedge clk);
        default input #1step;
        input mem_r, mem_wr, funct3, alu_result, rd2;
        input axi_arready, axi_rdata, axi_rresp, axi_rvalid;
        input axi_awready, axi_wready, axi_bresp, axi_bvalid;
        input load_data, stall_d, load_fault, store_fault;
        input misalign_load, misalign_store;
        input axi_araddr, axi_arvalid;
        input axi_awaddr, axi_awvalid;
        input axi_wdata, axi_wstrb, axi_wvalid;
        input axi_rready, axi_bready;
        input fsm_state;
        input just_completed;
    endclocking

    modport REQ_DRV (clocking cb, input clk, input rst_n);
    modport AXI_DRV (clocking cb, input clk, input rst_n);
    modport MON     (clocking mon_cb, input clk, input rst_n);
endinterface
`endif
