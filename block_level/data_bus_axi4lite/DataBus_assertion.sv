//=============================================================
// DataBus_assertion.sv
// Concurrent/immediate assertions A01-A12 (verification plan
// Section 6). Bound directly into DataBus_AXI4Lite so the
// properties have native visibility of internal signals (state,
// aw_hs_done, w_hs_done, aw_done_now, w_done_now) without needing
// to route them out as ports.
//=============================================================

// NOTE: relies on tb_top having already done
//   import uvm_pkg::*;
//   `include "uvm_macros.svh"
// before `including this file, so `uvm_error is available here.

`ifndef DATABUS_ASSERTION_SV
`define DATABUS_ASSERTION_SV

module DataBus_assertion (
    input logic        clk,
    input logic        rst_n,

    input logic        mem_r,
    input logic        mem_wr,

    input logic [31:0] load_data,
    input logic         stall_d,
    input logic         load_fault,
    input logic         store_fault,

    input logic [31:0] axi_araddr,
    input logic         axi_arvalid,
    input logic         axi_arready,

    input logic [31:0] axi_rdata,
    input logic [1:0]   axi_rresp,
    input logic         axi_rvalid,
    input logic         axi_rready,

    input logic [31:0] axi_awaddr,
    input logic         axi_awvalid,
    input logic         axi_awready,

    input logic [31:0] axi_wdata,
    input logic [3:0]   axi_wstrb,
    input logic         axi_wvalid,
    input logic         axi_wready,

    input logic [1:0]   axi_bresp,
    input logic         axi_bvalid,
    input logic         axi_bready,

    // Internal DUT signals, visible by name through `bind`
    input logic [2:0]   state,
    input logic          aw_hs_done,
    input logic          w_hs_done,
    input logic          aw_done_now,
    input logic          w_done_now
);

    localparam bit [2:0] S_IDLE       = 3'd0;
    localparam bit [2:0] S_READ_ADDR  = 3'd1;
    localparam bit [2:0] S_READ_DATA  = 3'd2;
    localparam bit [2:0] S_WRITE_REQ  = 3'd3;
    localparam bit [2:0] S_WRITE_RESP = 3'd4;
    localparam bit [2:0] S_FAULT      = 3'd5;

    //-------------------------------------------------
    // A01: arvalid/awvalid/wvalid stability until ready
    //-------------------------------------------------
    property p_valid_stable(valid, ready);
        @(posedge clk) disable iff (!rst_n)
        (valid && !ready) |=> valid;
    endproperty

    A01_arvalid_stable: assert property (p_valid_stable(axi_arvalid, axi_arready))
        else `uvm_error("ASSERT", "A01: axi_arvalid deasserted before axi_arready sampled high")

    A01_awvalid_stable: assert property (p_valid_stable(axi_awvalid, axi_awready))
        else `uvm_error("ASSERT", "A01: axi_awvalid deasserted before axi_awready sampled high")

    A01_wvalid_stable: assert property (p_valid_stable(axi_wvalid, axi_wready))
        else `uvm_error("ASSERT", "A01: axi_wvalid deasserted before axi_wready sampled high")

    //-------------------------------------------------
    // A02: address/data stability while valid & !ready
    //-------------------------------------------------
    A02_araddr_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_arvalid && !axi_arready) |=> $stable(axi_araddr))
        else `uvm_error("ASSERT", "A02: axi_araddr changed while arvalid high and arready low")

    A02_awaddr_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_awvalid && !axi_awready) |=> $stable(axi_awaddr))
        else `uvm_error("ASSERT", "A02: axi_awaddr changed while awvalid high and awready low")

    A02_wdata_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_wvalid && !axi_wready) |=> $stable(axi_wdata))
        else `uvm_error("ASSERT", "A02: axi_wdata changed while wvalid high and wready low")

    A02_wstrb_stable: assert property (
        @(posedge clk) disable iff (!rst_n)
        (axi_wvalid && !axi_wready) |=> $stable(axi_wstrb))
        else `uvm_error("ASSERT", "A02: axi_wstrb changed while wvalid high and wready low")

    //-------------------------------------------------
    // A03 / A04: rready / bready tied to FSM state
    //-------------------------------------------------
    A03_rready_eq_state: assert property (
        @(posedge clk) disable iff (!rst_n)
        axi_rready == (state == S_READ_DATA))
        else `uvm_error("ASSERT", "A03: axi_rready inconsistent with (state == READ_DATA)")

    A04_bready_eq_state: assert property (
        @(posedge clk) disable iff (!rst_n)
        axi_bready == (state == S_WRITE_RESP))
        else `uvm_error("ASSERT", "A04: axi_bready inconsistent with (state == WRITE_RESP)")

    //-------------------------------------------------
    // A05: stall_d tied to FSM state
    //-------------------------------------------------
    A05_stall_eq_state: assert property (
        @(posedge clk) disable iff (!rst_n)
        stall_d == (state != S_IDLE))
        else `uvm_error("ASSERT", "A05: stall_d inconsistent with (state != IDLE)")

    //-------------------------------------------------
    // A06: no AXI issued on a misaligned (FAULT) access
    //-------------------------------------------------
    A06_no_axi_on_fault: assert property (
        @(posedge clk) disable iff (!rst_n)
        (state == S_FAULT) |-> (!axi_arvalid && !axi_awvalid))
        else `uvm_error("ASSERT", "A06: AXI valid asserted while FSM diverted to FAULT")

    //-------------------------------------------------
    // A07: WSTRB is always one of the 7 legal patterns
    //-------------------------------------------------
    A07_wstrb_legal: assert property (
        @(posedge clk) disable iff (!rst_n)
        axi_wvalid |-> axi_wstrb inside {4'b0001, 4'b0010, 4'b0100, 4'b1000,
                                           4'b0011, 4'b1100, 4'b1111})
        else `uvm_error("ASSERT", "A07: axi_wstrb is not one of the 7 legal byte/half/word patterns")

    //-------------------------------------------------
    // A08: fault vs. success mutual exclusion
    //-------------------------------------------------
    A08_load_fault_mutex: assert property (
        @(posedge clk) disable iff (!rst_n)
        (state == S_READ_DATA && axi_rvalid && axi_rready && axi_rresp == 2'b00) |=> !load_fault)
        else `uvm_error("ASSERT", "A08: load_fault set on the same completion cycle as an OKAY read")

    A08_store_fault_mutex: assert property (
        @(posedge clk) disable iff (!rst_n)
        (state == S_WRITE_RESP && axi_bvalid && axi_bready && axi_bresp == 2'b00) |=> !store_fault)
        else `uvm_error("ASSERT", "A08: store_fault set on the same completion cycle as an OKAY write")

    //-------------------------------------------------
    // A09: WRITE_REQ only advances once both handshakes done
    //-------------------------------------------------
    A09_write_req_advance: assert property (
        @(posedge clk) disable iff (!rst_n)
        ($past(state) == S_WRITE_REQ && state == S_WRITE_RESP) |-> $past(aw_done_now && w_done_now))
        else `uvm_error("ASSERT", "A09: WRITE_REQ advanced to WRITE_RESP without both AW and W complete")

    //-------------------------------------------------
    // A10: no X/Z on outputs once out of reset
    //-------------------------------------------------
    A10_no_xz_outputs: assert property (
        @(posedge clk) disable iff (!rst_n)
        !$isunknown({load_data, load_fault, store_fault, stall_d,
                     axi_araddr, axi_arvalid, axi_awaddr, axi_awvalid,
                     axi_wdata, axi_wstrb, axi_wvalid, axi_rready, axi_bready}))
        else `uvm_error("ASSERT", "A10: X/Z observed on a DUT output post-reset")

    //-------------------------------------------------
    // A11: illegal state encoding recovers within 1 clock
    //-------------------------------------------------
    A11_legal_state_recovery: assert property (
        @(posedge clk) disable iff (!rst_n)
        (state inside {3'd6, 3'd7}) |=> (state inside {S_IDLE, S_READ_ADDR, S_READ_DATA, S_WRITE_REQ, S_WRITE_RESP, S_FAULT}))
        else `uvm_error("ASSERT", "A11: state did not recover to a legal encoding within one clock")

    //-------------------------------------------------
    // A12: reset initialization (immediate, checked once
    // per reset deassertion edge)
    //-------------------------------------------------
    always @(posedge rst_n) begin
        A12_reset_init: assert (state       == S_IDLE  &&
                                 load_data   == 32'h0   &&
                                 load_fault  == 1'b0    &&
                                 store_fault == 1'b0    &&
                                 axi_araddr  == 32'h0   &&
                                 axi_awaddr  == 32'h0   &&
                                 axi_wdata   == 32'h0   &&
                                 axi_wstrb   == 4'h0    &&
                                 axi_arvalid == 1'b0    &&
                                 axi_awvalid == 1'b0    &&
                                 axi_wvalid  == 1'b0)
            else `uvm_error("ASSERT", "A12: state/outputs not fully initialized immediately after reset deassertion")
    end

endmodule

bind DataBus_AXI4Lite DataBus_assertion u_DataBus_assertion (.*);

`endif // DATABUS_ASSERTION_SV
