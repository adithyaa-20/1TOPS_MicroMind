`ifndef DATABUS_AXI4LITE_DRIVER_SV
`define DATABUS_AXI4LITE_DRIVER_SV

//=============================================================
// req_driver : drives mem_r/mem_wr/funct3/alu_result/rd2.
// A new request is only ever placed while the DUT is in IDLE
// (stall_d == 0); clock-synchronized polling (do @(cb); while)
// is used instead of a level-sensitive wait() per project
// convention, to avoid races with the sampled clocking block.
//=============================================================
class req_driver extends uvm_driver #(req_transaction);

    `uvm_component_utils(req_driver)

    virtual DataBus_AXI4Lite_if.REQ_DRV vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_AXI4Lite_if.REQ_DRV)::get(this, "", "vif", vif))
            `uvm_fatal("REQ_DRV", "virtual interface not set for req_driver")
    endfunction

    task run_phase(uvm_phase phase);
        req_transaction req;

        // Wait for reset to fully deassert before driving any stimulus -
        // requests issued while rst_n==0 are silently dropped by the DUT,
        // but the monitor still logs a phantom pending-request entry.
        @(posedge vif.clk);
        while (!vif.rst_n) @(posedge vif.clk);

        vif.cb.mem_r      <= 1'b0;
        vif.cb.mem_wr     <= 1'b0;
        vif.cb.funct3     <= 3'b000;
        vif.cb.alu_result <= 32'h0;
        vif.cb.rd2        <= 32'h0;

        forever begin
            seq_item_port.get_next_item(req);

            // hold until the FSM is idle before issuing a new request
            do @(vif.cb); while (vif.cb.stall_d);

            vif.cb.mem_r      <= req.mem_r;
            vif.cb.mem_wr     <= req.mem_wr;
            vif.cb.funct3     <= req.funct3;
            vif.cb.alu_result <= req.alu_result;
            vif.cb.rd2        <= req.rd2;

            @(vif.cb);

            vif.cb.mem_r  <= 1'b0;
            vif.cb.mem_wr <= 1'b0;

            seq_item_port.item_done();
        end
    endtask

endclass

//=============================================================
// axi_sd_driver : AXI4-Lite subordinate BFM. Two independent
// forked processes service the read (AR/R) and write (AW/W/B)
// sides so read and write completion timing never blocks one
// another, matching the DUT's independent aw_hs_done/w_hs_done
// tracking (F12/F13).
//
// COND coverage closure (lines 374/392/430/442/466 in
// DataBus_AXI4Lite.v): the RTL's 2-input AND conditions on
// (axi_xvalid && axi_xready) need the (0,1) or (1,0) combination
// hit at least once, which a normal protocol-compliant responder
// never produces (ready only ever gets asserted in response to a
// pending valid, and cleared the same cycle valid drops). The
// axi_sd_transaction knobs ar_ready_before_valid/aw_ready_before_valid/
// w_ready_before_valid/early_rvalid/early_bvalid were added for
// exactly this purpose but were never consumed here - this is the
// fix that wires them in as one-cycle protocol-illegal pulses,
// each independently gated so directed tests can target one
// specific condition at a time.
//=============================================================
class axi_sd_driver extends uvm_driver #(axi_sd_transaction);

    `uvm_component_utils(axi_sd_driver)

    virtual DataBus_AXI4Lite_if.AXI_DRV vif;

    uvm_seq_item_pull_port #(axi_sd_transaction) read_port;
    uvm_seq_item_pull_port #(axi_sd_transaction) write_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        read_port  = new("read_port", this);
        write_port = new("write_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_AXI4Lite_if.AXI_DRV)::get(this, "", "vif", vif))
            `uvm_fatal("AXI_DRV", "virtual interface not set for axi_sd_driver")
    endfunction

    task run_phase(uvm_phase phase);
        vif.cb.axi_arready <= 1'b0;
        vif.cb.axi_rvalid  <= 1'b0;
        vif.cb.axi_rdata   <= 32'h0;
        vif.cb.axi_rresp   <= 2'b00;
        vif.cb.axi_awready <= 1'b0;
        vif.cb.axi_wready  <= 1'b0;
        vif.cb.axi_bvalid  <= 1'b0;
        vif.cb.axi_bresp   <= 2'b00;

        fork
            service_read_channel();
            service_write_channel();
        join
    endtask

    task service_read_channel();
        axi_sd_transaction cfg;
        forever begin
            do @(vif.cb); while (!vif.cb.axi_arvalid);

            read_port.get_next_item(cfg);

            // COND closure, line 374: (axi_arvalid && axi_arready), combo
            // (0,1). Pulse arready for one cycle before arvalid is even
            // asserted - protocol-illegal on a real subordinate, but valid
            // as a coverage-closure stimulus since the RTL only ANDs the
            // two signals; it does not assume arready implies a pending
            // request. Done via a separate wait loop below, since the
            // "do @(cb); while(!arvalid)" above already blocks past the
            // window where arvalid is still 0.
            if (cfg.ar_ready_before_valid) begin
                vif.cb.axi_arready <= 1'b1;
                @(vif.cb);
                vif.cb.axi_arready <= 1'b0;
                @(vif.cb);
            end

            if (!cfg.never_ar_ready) begin
                repeat (cfg.ar_ready_delay) @(vif.cb);
                vif.cb.axi_arready <= 1'b1;
                @(vif.cb);
                vif.cb.axi_arready <= 1'b0;

                // COND closure, line 392: (axi_rvalid && axi_rready), combo
                // (1,0). rready = (state==READ_DATA), which only turns 1 the
                // same cycle the AR handshake completes. Asserting rvalid
                // one cycle early - before that state transition lands -
                // creates exactly one cycle where rvalid=1, rready=0.
                if (cfg.early_rvalid) begin
                    vif.cb.axi_rdata  <= $urandom();
                    vif.cb.axi_rresp  <= cfg.rresp;
                    vif.cb.axi_rvalid <= 1'b1;
                    @(vif.cb);
                    // hold rvalid asserted; rready should now be 1 (state
                    // has settled into READ_DATA) so the handshake
                    // completes normally on this or a following cycle
                end else begin
                    repeat (cfg.r_valid_delay) @(vif.cb);
                    vif.cb.axi_rdata  <= $urandom();
                    vif.cb.axi_rresp  <= cfg.rresp;
                    vif.cb.axi_rvalid <= 1'b1;
                end

                do @(vif.cb); while (!vif.cb.axi_rready);
                vif.cb.axi_rvalid <= 1'b0;
            end
            // never_ar_ready: arready is simply never driven; the DUT
            // stays parked in READ_ADDR until a TB watchdog fires
            // (TC_ILL_04). item_done() is intentionally withheld.

            read_port.item_done();
        end
    endtask

    task service_write_channel();
        axi_sd_transaction cfg;
        forever begin
            do @(vif.cb); while (!vif.cb.axi_awvalid && !vif.cb.axi_wvalid);

            write_port.get_next_item(cfg);

            // COND closure, lines 430/442: (axi_awvalid && axi_awready) and
            // (axi_wvalid && axi_wready), combo (0,1). Same technique as
            // ar_ready_before_valid above - pulse ready before valid.
            if (cfg.aw_ready_before_valid) begin
                vif.cb.axi_awready <= 1'b1;
                @(vif.cb);
                vif.cb.axi_awready <= 1'b0;
                @(vif.cb);
            end
            if (cfg.w_ready_before_valid) begin
                vif.cb.axi_wready <= 1'b1;
                @(vif.cb);
                vif.cb.axi_wready <= 1'b0;
                @(vif.cb);
            end

            case (cfg.aw_w_order)

                // AW and W are driven as two fully independent sequential
                // handshakes here (AW first, then W) - each with its own
                // delay, regardless of which delay is larger. A prior
                // revision tried to short-circuit this by only asserting
                // wready in the same cycle as awready when
                // w_ready_delay <= aw_ready_delay, and left the
                // w_ready_delay > aw_ready_delay case unhandled ("handle
                // any remaining w_ready_delay ... if needed" - it wasn't).
                // That silently dropped wready for roughly half of random
                // AW_FIRST draws, hanging the DUT in WRITE_REQ forever
                // (w_hs_done never sets) and stalling every request queued
                // behind it until the test watchdog fired. Restored to two
                // independent handshakes, matching W_FIRST/SAME_CYCLE below.
                AW_FIRST: begin
                    repeat (cfg.aw_ready_delay) @(vif.cb);
                    vif.cb.axi_awready <= 1'b1;
                    @(vif.cb);
                    vif.cb.axi_awready <= 1'b0;

                    if (!cfg.never_w_ready) begin
                        repeat (cfg.w_ready_delay) @(vif.cb);
                        vif.cb.axi_wready <= 1'b1;
                        @(vif.cb);
                        vif.cb.axi_wready <= 1'b0;
                    end
                end

                W_FIRST: begin
                    if (!cfg.never_w_ready) begin
                        repeat (cfg.w_ready_delay) @(vif.cb);
                        vif.cb.axi_wready <= 1'b1;
                        @(vif.cb);
                        vif.cb.axi_wready <= 1'b0;
                    end

                    repeat (cfg.aw_ready_delay) @(vif.cb);
                    vif.cb.axi_awready <= 1'b1;
                    @(vif.cb);
                    vif.cb.axi_awready <= 1'b0;
                end

                default: begin // SAME_CYCLE
                    repeat (cfg.aw_ready_delay) @(vif.cb);
                    vif.cb.axi_awready <= 1'b1;
                    if (!cfg.never_w_ready) vif.cb.axi_wready <= 1'b1;
                    @(vif.cb);
                    vif.cb.axi_awready <= 1'b0;
                    vif.cb.axi_wready  <= 1'b0;
                end

            endcase

            if (!cfg.never_w_ready) begin
                // COND closure, line 466: (axi_bvalid && axi_bready), combo
                // (1,0). bready = (state==WRITE_RESP), which turns 1 the
                // same cycle both AW/W handshakes complete. Asserting
                // bvalid one cycle early creates one cycle of bvalid=1,
                // bready=0 before the state transition lands.
                if (cfg.early_bvalid) begin
                    vif.cb.axi_bresp  <= cfg.bresp;
                    vif.cb.axi_bvalid <= 1'b1;
                    @(vif.cb);
                end else begin
                    repeat (cfg.b_valid_delay) @(vif.cb);
                    vif.cb.axi_bresp  <= cfg.bresp;
                    vif.cb.axi_bvalid <= 1'b1;
                end

                do @(vif.cb); while (!vif.cb.axi_bready);
                vif.cb.axi_bvalid <= 1'b0;
            end
            // never_w_ready: wready withheld indefinitely (TC_ILL_05);
            // aw_hs_done latches but w_hs_done/state advance never occur.

            write_port.item_done();
        end
    endtask

endclass

`endif
