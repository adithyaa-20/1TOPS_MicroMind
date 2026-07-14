//=============================================================
// DataBus_monitor.sv
// Passive monitor. Uses the dut_state backdoor probe to shadow-
// track the FSM cycle by cycle and assembles one DataBus_mon_txn
// per completed load, store, or FAULT diversion, broadcast on
// the analysis port for the scoreboard and coverage collector.
//=============================================================

`ifndef DATABUS_MONITOR_SV
`define DATABUS_MONITOR_SV

class DataBus_monitor extends uvm_monitor;

    `uvm_component_utils(DataBus_monitor)

    virtual DataBus_if vif;
    uvm_analysis_port #(DataBus_mon_txn) ap;

    // FSM state encoding, mirrors localparams in DataBus_AXI4Lite
    localparam bit [2:0] S_IDLE       = 3'd0;
    localparam bit [2:0] S_READ_ADDR  = 3'd1;
    localparam bit [2:0] S_READ_DATA  = 3'd2;
    localparam bit [2:0] S_WRITE_REQ  = 3'd3;
    localparam bit [2:0] S_WRITE_RESP = 3'd4;
    localparam bit [2:0] S_FAULT      = 3'd5;

    function new(string name = "DataBus_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "virtual interface not set for DataBus_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            fork
                begin
                    collect();
                    disable reset_watch;
                end
                begin : reset_watch
                    @(negedge vif.rst_n);
                end
            join_any
            disable fork;
            @(posedge vif.rst_n); // wait out reset before resuming collection
        end
    endtask

    //-----------------------------------------------------
    // Single pass: wait for a request to be accepted from
    // IDLE, follow it through to completion, emit the txn.
    // Returns (without emitting) if reset interrupts — the
    // outer run_phase loop handles re-synchronizing.
    //-----------------------------------------------------
    task collect();
        DataBus_mon_txn txn;
        bit aw_seen_done, w_seen_done;

        forever begin
            @(vif.mon_cb);

            if (vif.mon_cb.dut_state != S_IDLE) continue;
            if (!(vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) continue;

            // Request accepted this cycle
            txn = DataBus_mon_txn::type_id::create("txn");
            txn.mem_r         = vif.mon_cb.mem_r;
            txn.mem_wr        = vif.mon_cb.mem_wr;
            txn.mem_r_and_wr  = vif.mon_cb.mem_r && vif.mon_cb.mem_wr;
            txn.funct3        = vif.mon_cb.funct3;
            txn.alu_result    = vif.mon_cb.alu_result;
            txn.rd2           = vif.mon_cb.rd2;
            txn.went_to_fault = 1'b0;
            aw_seen_done = 1'b0;
            w_seen_done  = 1'b0;

            // Advance one cycle to see which branch the DUT took
            @(vif.mon_cb);

            if (vif.mon_cb.dut_state == S_FAULT) begin
                txn.went_to_fault = 1'b1;
                txn.load_fault    = vif.mon_cb.load_fault;
                txn.store_fault   = vif.mon_cb.store_fault;
                @(vif.mon_cb); // FAULT always returns to IDLE next cycle
                ap.write(txn);
                continue;
            end

            if (vif.mon_cb.dut_state == S_READ_ADDR) begin
                txn.axi_araddr = vif.mon_cb.axi_araddr;

                // Wait for AR handshake (check current cycle before advancing,
                // so a same-cycle handshake at zero ar_latency isn't skipped)
                while (!(vif.mon_cb.axi_arvalid && vif.mon_cb.axi_arready)) @(vif.mon_cb);
                @(vif.mon_cb); // move into READ_DATA

                // Wait for R handshake (same check-first fix; this is the one
                // that was causing load_data mismatches on zero/low r_latency
                // by locking onto the NEXT transaction's handshake instead)
                while (!(vif.mon_cb.axi_rvalid && vif.mon_cb.axi_rready)) @(vif.mon_cb);
                txn.axi_rresp          = vif.mon_cb.axi_rresp;
                txn.axi_rdata_captured = vif.mon_cb.axi_rdata;

                @(vif.mon_cb); // back to IDLE with load_data/load_fault updated
                txn.load_data  = vif.mon_cb.load_data;
                txn.load_fault = vif.mon_cb.load_fault;
                ap.write(txn);
                continue;
            end

            if (vif.mon_cb.dut_state == S_WRITE_REQ) begin
                txn.axi_awaddr = vif.mon_cb.axi_awaddr;
                txn.axi_wdata  = vif.mon_cb.axi_wdata;
                txn.axi_wstrb  = vif.mon_cb.axi_wstrb;

                // Track AW/W completion independently for CG05 ordering.
                // Check current cycle FIRST, then advance, so a same-cycle
                // AW/W handshake on entry to WRITE_REQ (zero aw/w_latency)
                // is not missed.
                forever begin
                    bit aw_hs, w_hs;
                    aw_hs = vif.mon_cb.axi_awvalid && vif.mon_cb.axi_awready;
                    w_hs  = vif.mon_cb.axi_wvalid  && vif.mon_cb.axi_wready;

                    if (aw_hs && w_hs && !aw_seen_done && !w_seen_done) txn.aw_w_same_cycle = 1'b1;
                    else if (aw_hs && !aw_seen_done && !w_seen_done) txn.aw_completed_first = 1'b1;
                    else if (w_hs && !w_seen_done && !aw_seen_done) txn.w_completed_first = 1'b1;

                    if (aw_hs) aw_seen_done = 1'b1;
                    if (w_hs)  w_seen_done  = 1'b1;

                    if (aw_seen_done && w_seen_done) break;
                    @(vif.mon_cb);
                end

                @(vif.mon_cb); // move into WRITE_RESP

                // Wait for B handshake (check-first fix)
                while (!(vif.mon_cb.axi_bvalid && vif.mon_cb.axi_bready)) @(vif.mon_cb);
                txn.axi_bresp = vif.mon_cb.axi_bresp;

                @(vif.mon_cb); // back to IDLE with store_fault updated
                txn.store_fault = vif.mon_cb.store_fault;
                ap.write(txn);
                continue;
            end

            // dut_state is an illegal/unused encoding (forced) — do not
            // attempt to track a transaction through it; let the next
            // pass resynchronize once it returns to IDLE.
        end
    endtask

endclass

`endif // DATABUS_MONITOR_SV
