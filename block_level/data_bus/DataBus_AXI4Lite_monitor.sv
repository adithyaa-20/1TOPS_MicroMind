`ifndef DATABUS_AXI4LITE_MONITOR_SV
`define DATABUS_AXI4LITE_MONITOR_SV

//=============================================================
// req_monitor : observes one full request/response cycle
// (mem_r/mem_wr assertion in IDLE through stall_d returning
// low) and packages it into a req_mon_item for the scoreboard
// and coverage collector.
//
// The item is written TWICE:
//   1) at issue time (is_complete=0)  - pushes into the
//      scoreboard's pending queue immediately, so it can never
//      race against axi_monitor's completion-triggered pop.
//   2) at completion time (is_complete=1) - the SAME item
//      object (by handle) is updated in place with
//      load_data/load_fault/store_fault once the transaction
//      returns to IDLE, and re-written so the scoreboard can
//      run its misalignment-only fault checks.
//
// FIX (missed misalignment fault): load_fault/store_fault are
// asserted COMBINATIONALLY at issue time on this DUT -- same
// cycle as misalign_load/misalign_store, which this monitor
// already samples at issue for exactly that reason. The fault
// pulse is gone by completion time (often many cycles later,
// once stall_d finally deasserts), so sampling load_fault/
// store_fault only at completion silently missed every
// misalignment-triggered fault (always read back as 0).
// A response-triggered fault (RRESP/BRESP bus error) genuinely
// can only be known at completion time, so both sampling points
// are needed; the two are ORed together so neither source is
// lost.
//=============================================================
class req_monitor extends uvm_monitor;

    `uvm_component_utils(req_monitor)

    virtual DataBus_AXI4Lite_if.MON vif;
    uvm_analysis_port #(req_mon_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_AXI4Lite_if.MON)::get(this, "", "vif", vif))
            `uvm_fatal("REQ_MON", "virtual interface not set for req_monitor")
    endfunction

    task run_phase(uvm_phase phase);
    req_mon_item item;
    bit waiting_complete;
    waiting_complete = 1'b0;

        forever begin
                @(vif.mon_cb);

                if (!waiting_complete) begin
                    if ((vif.mon_cb.fsm_state == 3'd0) && (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin
                        item = req_mon_item::type_id::create("item");
                        item.mem_r          = vif.mon_cb.mem_r;
                        item.mem_wr         = vif.mon_cb.mem_wr;
                        item.funct3         = vif.mon_cb.funct3;
                        item.alu_result     = vif.mon_cb.alu_result;
                        item.rd2            = vif.mon_cb.rd2;
                        item.misalign_load  = vif.mon_cb.misalign_load;
                        item.misalign_store = vif.mon_cb.misalign_store;
                        // Capture load_fault/store_fault HERE too: on this DUT
                        // they are asserted combinationally at issue time for
                        // misaligned accesses (same cycle as misalign_load/
                        // misalign_store above) and can pulse low again long
                        // before completion. Completion-time sampling alone
                        // misses this entirely.
                        item.load_fault     = vif.mon_cb.load_fault;
                        item.store_fault    = vif.mon_cb.store_fault;
                        item.is_complete    = 1'b0;
                        ap.write(item);
                        waiting_complete = 1'b1;
                    end
                end
                else begin
                    // Accumulate load_fault/store_fault on EVERY cycle the
                    // transaction is outstanding, not just at completion.
                    // On this DUT, a misaligned access pulses load_fault/
                    // store_fault for exactly one cycle -- the FAULT state,
                    // which is itself a stall_d==1 cycle. Sampling only at
                    // issue (before the pulse) and only at completion once
                    // stall_d drops back to 0 (after the pulse) brackets the
                    // pulse exactly and never observes it. OR-ing the signal
                    // in every cycle here catches it regardless of which
                    // cycle it lands on relative to stall_d.
                    item.load_fault  = item.load_fault  | vif.mon_cb.load_fault;
                    item.store_fault = item.store_fault | vif.mon_cb.store_fault;

                    if (!vif.mon_cb.stall_d) begin
                        item.load_data   = vif.mon_cb.load_data;
                        item.is_complete = 1'b1;
                     `uvm_info("DBG_RACE", $sformatf("MON_SET time=%0t item_id=%0d load_data=%0h", $time, item.get_inst_id(), item.load_data), UVM_LOW)
                        ap.write(item);
                        waiting_complete = 1'b0;

                        // same-cycle check: a back-to-back request may already be
                        // asserted on this exact IDLE cycle. Exclude the
                        // just_completed release cycle, where mem_r/mem_wr are
                        // stale-high from the transaction we just captured above
                        // (IE has not advanced yet) -- without this guard we'd
                        // spawn a phantom duplicate item for a non-new request.
                        if ((vif.mon_cb.fsm_state == 3'd0) && !vif.mon_cb.just_completed &&
                            (vif.mon_cb.mem_r || vif.mon_cb.mem_wr)) begin
                            item = req_mon_item::type_id::create("item");
                            item.mem_r          = vif.mon_cb.mem_r;
                            item.mem_wr         = vif.mon_cb.mem_wr;
                            item.funct3         = vif.mon_cb.funct3;
                            item.alu_result     = vif.mon_cb.alu_result;
                            item.rd2            = vif.mon_cb.rd2;
                            item.misalign_load  = vif.mon_cb.misalign_load;
                            item.misalign_store = vif.mon_cb.misalign_store;
                            item.load_fault     = vif.mon_cb.load_fault;
                            item.store_fault    = vif.mon_cb.store_fault;
                            item.is_complete    = 1'b0;
                            ap.write(item);
                            waiting_complete = 1'b1;
                        end
                    end
                end
        end
    endtask



endclass

//=============================================================
// axi_monitor : observes AR/R and AW/W/B handshakes and
// packages completed read or write AXI transactions.
//
// The read and write sides run as two independent concurrent
// processes (fork/join) rather than one shared sequential loop.
// Previously, while this monitor was blocked inside the read
// side's `do @(vif.mon_cb); while (!(rvalid && rready));` wait,
// it could not observe AWVALID/WVALID/BVALID handshakes
// happening on the bus during those same cycles - any write
// completion landing in that window was silently dropped,
// permanently desyncing the scoreboard's pending_req_q by one
// entry. Splitting into independent tasks means waiting on one
// channel never blocks observing the other.
//=============================================================
class axi_monitor extends uvm_monitor;

    `uvm_component_utils(axi_monitor)

    virtual DataBus_AXI4Lite_if.MON vif;
    uvm_analysis_port #(axi_mon_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_AXI4Lite_if.MON)::get(this, "", "vif", vif))
            `uvm_fatal("AXI_MON", "virtual interface not set for axi_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        fork
            read_side();
            write_side();
        join
    endtask

    task read_side();
    axi_mon_item item;
    bit [31:0] araddr_q[$];

    forever begin
        @(vif.mon_cb);

        if (vif.mon_cb.axi_arvalid && vif.mon_cb.axi_arready) begin
            araddr_q.push_back(vif.mon_cb.axi_araddr);
        end

        if (vif.mon_cb.axi_rvalid && vif.mon_cb.axi_rready) begin
            item = axi_mon_item::type_id::create("r_item");
            if (araddr_q.size()) item.araddr = araddr_q.pop_front();
            item.rdata       = vif.mon_cb.axi_rdata;
            item.rresp       = vif.mon_cb.axi_rresp;
            item.r_txn_valid = 1'b1;
            fork
                automatic axi_mon_item push_item = item;
                begin
                    while (vif.mon_cb.stall_d) @(vif.mon_cb);
                    ap.write(push_item);
                end
            join_none
        end
    end
endtask
    task write_side();
        axi_mon_item item;
        bit [31:0] awaddr_q[$];
        bit [31:0] wdata_q[$];
        bit [3:0]  wstrb_q[$];
        int unsigned aw_cycle, w_cycle, cur_cycle;

        aw_cycle = 0;
        w_cycle  = 0;
        cur_cycle = 0;

        forever begin
            @(vif.mon_cb);
            cur_cycle++;

            if (vif.mon_cb.axi_awvalid && vif.mon_cb.axi_awready) begin
                awaddr_q.push_back(vif.mon_cb.axi_awaddr);
                aw_cycle = cur_cycle;
            end

            if (vif.mon_cb.axi_wvalid && vif.mon_cb.axi_wready) begin
                wdata_q.push_back(vif.mon_cb.axi_wdata);
                wstrb_q.push_back(vif.mon_cb.axi_wstrb);
                w_cycle = cur_cycle;
            end

            if (vif.mon_cb.axi_bvalid && vif.mon_cb.axi_bready) begin
                item = axi_mon_item::type_id::create("w_item");

                if (awaddr_q.size()) item.awaddr = awaddr_q.pop_front();
                if (wdata_q.size())  item.wdata  = wdata_q.pop_front();
                if (wstrb_q.size())  item.wstrb  = wstrb_q.pop_front();

                item.bresp        = vif.mon_cb.axi_bresp;
                item.w_txn_valid  = 1'b1;
                fork
                    begin
                        // store_fault is asserted via non-blocking assign the SAME
                        // cycle bvalid/bready fire (WRITE_RESP block, DataBus_AXI4Lite.v
                        // ~line 481), so its new value is only visible on the NEXT
                        // clocking-block sample. Wait one edge before reading it, then
                        // push the completed item once the value has settled.
                        @(vif.mon_cb);
                        item.store_fault_bus = vif.mon_cb.store_fault;
                        if (aw_cycle < w_cycle)      item.order = AW_FIRST;
                        else if (w_cycle < aw_cycle) item.order = W_FIRST;
                        else                         item.order = SAME_CYCLE;
                        item.order_latency = (aw_cycle > w_cycle) ? (aw_cycle - w_cycle) : (w_cycle - aw_cycle);
                        ap.write(item);
                    end
                join_none

            end
        end
    endtask

endclass

`endif
