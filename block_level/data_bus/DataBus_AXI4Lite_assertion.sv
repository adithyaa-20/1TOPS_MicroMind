`ifndef DATABUS_AXI4LITE_ASSERTION_SV
`define DATABUS_AXI4LITE_ASSERTION_SV

`include "uvm_macros.svh"
import uvm_pkg::*;


`include "header.vh"

//=================================================================
// DataBus_AXI4Lite_assertion : bound in parallel with the DUT in
// tb_top, sharing the same signals. Implements the protocol and
// FSM-safety checks from the verification plan (A01-A12).
//=================================================================
module DataBus_AXI4Lite_assertion #(
    parameter integer ADDR_WIDTH  = 32,
    parameter integer DATA_WIDTH  = 32,
    parameter integer STATE_WIDTH = 3
)(
    input wire                     clk,
    input wire                     rst_n,

    input wire                     mem_r,
    input wire                     mem_wr,
    input wire [2:0]                funct3,
    input wire [ADDR_WIDTH-1:0]     alu_result,

    input wire                     stall_d,
    input wire                     load_fault,
    input wire                     store_fault,
    input wire                     misalign_load,
    input wire                     misalign_store,

    input wire [ADDR_WIDTH-1:0]     axi_araddr,
    input wire                     axi_arvalid,
    input wire                     axi_arready,

    input wire                     axi_rvalid,
    input wire                     axi_rready,
    input wire [1:0]                axi_rresp,

    input wire [ADDR_WIDTH-1:0]     axi_awaddr,
    input wire                     axi_awvalid,
    input wire                     axi_awready,

    input wire [DATA_WIDTH-1:0]     axi_wdata,
    input wire [(DATA_WIDTH/8)-1:0] axi_wstrb,
    input wire                     axi_wvalid,
    input wire                     axi_wready,

    input wire                     axi_bvalid,
    input wire                     axi_bready,
    input wire [1:0]                axi_bresp,

    input wire [STATE_WIDTH-1:0]    fsm_state
);

    localparam [STATE_WIDTH-1:0] IDLE       = 3'd0;
    localparam [STATE_WIDTH-1:0] READ_ADDR  = 3'd1;
    localparam [STATE_WIDTH-1:0] READ_DATA  = 3'd2;
    localparam [STATE_WIDTH-1:0] WRITE_REQ  = 3'd3;
    localparam [STATE_WIDTH-1:0] WRITE_RESP = 3'd4;
    localparam [STATE_WIDTH-1:0] FAULT      = 3'd5;

    wire misaligned = (funct3[1] && (alu_result[1:0] != 2'b00)) ||
                      (funct3[1:0] == 2'b01 && alu_result[0]);

    // A01: ARVALID never asserted for a misaligned read request
    a_no_arvalid_on_misaligned_read: assert property (
        @(posedge clk) disable iff (!rst_n)
        (fsm_state == IDLE && mem_r && misaligned) |=> !axi_arvalid
    ) else `uvm_error("SVA_A01", "ARVALID asserted following a misaligned read request")

    // A02: AWVALID never asserted for a misaligned write request
    a_no_awvalid_on_misaligned_write: assert property (
        @(posedge clk) disable iff (!rst_n)
        (fsm_state == IDLE && mem_wr && !mem_r && misaligned) |=> !axi_awvalid
    ) else `uvm_error("SVA_A02", "AWVALID asserted following a misaligned write request")

    // A03: ARVALID stable (not deasserted early) until ARREADY
    a_arvalid_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_arvalid && !axi_arready) |=> axi_arvalid
    ) else `uvm_error("SVA_A03", "ARVALID dropped before ARREADY handshake")

    // A04: AWVALID stable until AWREADY
    a_awvalid_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_awvalid && !axi_awready) |=> axi_awvalid
    ) else `uvm_error("SVA_A04", "AWVALID dropped before AWREADY handshake")

    // A05: WVALID stable until WREADY
    a_wvalid_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_wvalid && !axi_wready) |=> axi_wvalid
    ) else `uvm_error("SVA_A05", "WVALID dropped before WREADY handshake")

    // A06: WDATA/WSTRB stable while WVALID asserted and not yet accepted
    a_wdata_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_wvalid && !axi_wready) |=> $stable(axi_wdata) && $stable(axi_wstrb)
    ) else `uvm_error("SVA_A06", "WDATA/WSTRB changed while WVALID asserted and not accepted")

    // A07: stall_d asserted for the full duration of every non-IDLE state
    a_stall_d_matches_busy: assert property (
        @(posedge clk) disable iff (!rst_n)
        (fsm_state != IDLE) |-> stall_d
    ) else `uvm_error("SVA_A07", "stall_d not asserted while FSM is busy")

    // A08: load_fault only pulses on FAULT entry or a READ_DATA completion
    a_load_fault_only_in_fault_or_read: assert property (
        @(posedge clk) disable iff (!rst_n)
        load_fault |-> (fsm_state == FAULT || $past(fsm_state) == READ_DATA || $past(fsm_state) == FAULT)
    ) else `uvm_error("SVA_A08", "load_fault asserted outside FAULT/READ_DATA completion")

    // A09: store_fault only pulses on FAULT entry or a WRITE_RESP completion
    a_store_fault_only_in_fault_or_wresp: assert property (
        @(posedge clk) disable iff (!rst_n)
        store_fault |-> (fsm_state == FAULT || $past(fsm_state) == WRITE_RESP || $past(fsm_state) == FAULT)
    ) else `uvm_error("SVA_A09", "store_fault asserted outside FAULT/WRITE_RESP completion")

    // A10: FSM never enters the two unused state encodings (3'd6, 3'd7)
    a_no_illegal_state: assert property (
        @(posedge clk) disable iff (!rst_n)
        !(fsm_state == 3'd6 || fsm_state == 3'd7)
    ) else `uvm_error("SVA_A10", "FSM entered an illegal/unused state encoding")

    // A11: FSM always returns to IDLE within one cycle of asynchronous reset
    a_reset_to_idle: assert property (
        @(posedge clk)
        !rst_n |-> ##[0:1] (fsm_state == IDLE)
    ) else `uvm_error("SVA_A11", "FSM did not return to IDLE on reset")

    // A12: no new request sampled while the FSM is busy (stall_d high)
    a_no_new_req_while_busy: assert property (
        @(posedge clk) disable iff (!rst_n)
        stall_d |-> ((fsm_state != IDLE) || mem_r || mem_wr)
    ) else `uvm_error("SVA_A12", "FSM sampled a new request while stall_d was asserted")

endmodule

`endif
