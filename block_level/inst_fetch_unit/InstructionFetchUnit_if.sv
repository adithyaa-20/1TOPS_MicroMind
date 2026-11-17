//=============================================================================
// InstructionFetchUnit_if.sv
// Bundles the two logical interfaces called out in the test plan (Sec 2.1):
//   - Agent 1: AXI4-Lite subordinate (AR + R channel)
//   - Agent 2: control interface (pc_current, flush_i)
// into a single virtual interface, consistent with the single-agent template
// already used on AluUnit/TrapHandler/etc for this project.
//
// FIX (this revision): illegal_state_req is now sampled by mon_cb so the
// scoreboard can observe the async illegal-state force performed by
// tb_top's watcher and keep its shadow FSM in sync with the DUT.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_IF_SV
`define INSTRUCTIONFETCHUNIT_IF_SV
interface InstructionFetchUnit_if #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32,
    parameter integer STATE_WIDTH = 2
)(
    input wire clk
);
    // Reset is owned by this interface (not the module port list) so that
    // TC_DIR_09 / TC_ILL-style mid-transaction async reset injection can be
    // driven directly from a sequence/driver without a separate backdoor path.
    logic rst_n;
    // ---------------- Control interface (Agent 2) ----------------
    logic [ADDR_WIDTH-1:0] pc_current;
    logic                  flush_i;
    // ---------------- AXI4-Lite Read Address Channel (Agent 1) ----------------
    logic [ADDR_WIDTH-1:0] axi_araddr;
    logic                  axi_arvalid;
    logic                  axi_arready;
    // ---------------- AXI4-Lite Read Data Channel (Agent 1) ----------------
    logic [DATA_WIDTH-1:0] axi_rdata;
    logic [1:0]            axi_rresp;
    logic                  axi_rvalid;
    logic                  axi_rready;
    // ---------------- DUT outputs ----------------
    logic [DATA_WIDTH-1:0] instr_fetch_out;
    logic [ADDR_WIDTH-1:0] pc_current_o;
    logic                  fetch_valid;
    logic                  stall_i;
    logic                  instruction_access_fault;
    // ---------------- Backdoor illegal-state-force handshake ----------------
    // (TC_DIR_10 / TC_ILL_02) - tb_top owns a watcher process that forces
    // dut.state = 2'b11 for one cycle whenever illegal_state_req pulses.
    logic illegal_state_req;
    logic pc_freeze;
    // ---------------- DUT internal FSM state (coverage visibility) ----------------
    // Driven by tb_top from dut.state, mirroring how the illegal-state-force
    // watcher already reaches into the DUT hierarchically. Needed because
    // coverage previously inferred FSM state from instruction_access_fault,
    // which is unrelated to the ILLEGAL (2'b11) encoding and never fires
    // during it -- see InstructionFetchUnit_coverage.sv history.
    logic [STATE_WIDTH-1:0] dut_state;
    // ---------------------------------------------------------
    // Driver clocking block
    // ---------------------------------------------------------
    clocking drv_cb @(posedge clk);
        default input #1step output #1step;
        output pc_current, flush_i;
	output pc_freeze;
        output axi_arready, axi_rdata, axi_rresp, axi_rvalid;
        output illegal_state_req;
        input  axi_araddr, axi_arvalid;
        input  axi_rready;
        input  instr_fetch_out, pc_current_o, fetch_valid, stall_i, instruction_access_fault;
    endclocking
    // ---------------------------------------------------------
    // Monitor clocking block (samples everything, drives nothing)
    // ---------------------------------------------------------
    clocking mon_cb @(posedge clk);
        default input #1step;
        input pc_current, flush_i;
        input axi_araddr, axi_arvalid, axi_arready;
        input axi_rdata, axi_rresp, axi_rvalid, axi_rready;
        input instr_fetch_out, pc_current_o, fetch_valid, stall_i, instruction_access_fault;
        input illegal_state_req;
        input dut_state;
    endclocking
    modport DRIVER  (clocking drv_cb, input clk, output rst_n, import pulse_async_reset);
    modport MONITOR (clocking mon_cb, input clk, rst_n);
    // Convenience task used only by the driver for the async-reset test
    // (TC_DIR_09) - asynchronous, so intentionally NOT routed through drv_cb.
    task automatic pulse_async_reset(input int unsigned low_cycles = 1);
        rst_n = 1'b0;
        repeat (low_cycles) @(negedge clk);
        rst_n = 1'b1;
    endtask
endinterface
`endif
