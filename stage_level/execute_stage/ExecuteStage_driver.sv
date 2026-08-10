class ex_driver extends uvm_driver #(ex_seq_item);

    `uvm_component_utils(ex_driver)

    virtual ExecuteStage_if.DRIVER vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual ExecuteStage_if.DRIVER)::get(this, "", "vif", vif))
            `uvm_fatal("EX_DRV", "virtual interface ExecuteStage_if.DRIVER not set")
    endfunction

    task run_phase(uvm_phase phase);
        ex_seq_item req;
        drive_idle();
        wait (vif.rst_n === 1'b1);
        @(vif.drv_cb);   // align once before the first item

        forever begin
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();

            // FIX (this revision): the previous version unconditionally
            // consumed one extra edge here (clearing mem_r_ie/mem_wr_ie)
            // before ever checking stall_d/md_busy, even for instructions
            // that never stall. Since ex_monitor publishes an ex_out_txn
            // on every single clock edge unconditionally, that extra edge
            // -- still carrying this item's stale op_code_ie/alu_ctrl_ie/
            // rd_1_ie/etc. -- was captured as a spurious second ex_out_txn
            // per instruction, corrupting every piece of sequential state
            // in ex_ref_model::predict() that advances once per call
            // (md_cycles_remaining, expected_rd_cnt/expected_wr_cnt,
            // alu_result_fw_reg_model). The check-for-stall edge and the
            // first hold/drive edge are now the same edge: nothing is
            // driven here beyond advancing to the edge where stall_d/
            // md_busy caused by this item becomes valid.
            @(vif.drv_cb);

            // Hold this instruction on the bus while EX is stalled --
            // real ID/EX register would not accept a new instruction here.
            // mem_r_ie/mem_wr_ie are dropped to 0 only once we know a
            // hold is actually needed (DataBus_AXI4Lite only samples
            // mem_r/mem_wr while in IDLE, so leaving them asserted for
            // this single checking edge is harmless -- the FSM has
            // already left IDLE in response to this item by the time
            // this edge is sampled).
            while (vif.drv_cb.stall_d || vif.drv_cb.md_busy) begin
                vif.drv_cb.mem_r_ie  <= 1'b0;
                vif.drv_cb.mem_wr_ie <= 1'b0;
                vif.drv_cb.op_code_ie        <= req.op_code_ie;
                vif.drv_cb.fn_3_ie           <= req.fn_3_ie;
                vif.drv_cb.alu_src_ie        <= req.alu_src_ie;
                vif.drv_cb.alu_ctrl_ie       <= req.alu_ctrl_ie;
                vif.drv_cb.result_src_ie     <= req.result_src_ie;
                vif.drv_cb.rd_1_ie           <= req.rd_1_ie;
                vif.drv_cb.rd_2_ie           <= req.rd_2_ie;
                vif.drv_cb.pc_out_ie         <= req.pc_out_ie;
                vif.drv_cb.imm_ex_ie         <= req.imm_ex_ie;
                vif.drv_cb.pc_next_ie        <= req.pc_next_ie;
                vif.drv_cb.inst_decoder_mret <= req.inst_decoder_mret;
                vif.drv_cb.trap_taken        <= req.trap_taken;
                vif.drv_cb.fw_1              <= req.fw_1;
                vif.drv_cb.fw_2              <= req.fw_2;
                vif.drv_cb.csr_rdata         <= req.csr_rdata;
                @(vif.drv_cb);   // exactly one edge per iteration
            end
            // Loop back: drive_item() for the NEXT req drives immediately
            // (no leading wait), taking effect starting at this same edge
            // -- no extra idle/echo cycle inserted between instructions.
        end
    endtask

    task drive_idle();
        vif.drv_cb.op_code_ie        <= '0;
        vif.drv_cb.fn_3_ie           <= '0;
        vif.drv_cb.mem_wr_ie         <= '0;
        vif.drv_cb.mem_r_ie          <= '0;
        vif.drv_cb.alu_src_ie        <= '0;
        vif.drv_cb.alu_ctrl_ie       <= '0;
        vif.drv_cb.result_src_ie     <= '0;
        vif.drv_cb.rd_1_ie           <= '0;
        vif.drv_cb.rd_2_ie           <= '0;
        vif.drv_cb.pc_out_ie         <= '0;
        vif.drv_cb.imm_ex_ie         <= '0;
        vif.drv_cb.pc_next_ie        <= '0;
        vif.drv_cb.inst_decoder_mret <= '0;
        vif.drv_cb.trap_taken        <= '0;
        vif.drv_cb.fw_1              <= 1'b1;
        vif.drv_cb.fw_2              <= 1'b1;
        vif.drv_cb.csr_rdata         <= '0;
    endtask

    task drive_item(ex_seq_item req);
        // NOTE: no leading @(vif.drv_cb) -- run_phase has already
        // advanced to the edge at which this item's fields should take
        // effect (either the alignment edge before the first item, or
        // the edge where the previous item's stall/md_busy check just
        // came back clear).
        vif.drv_cb.op_code_ie        <= req.op_code_ie;
        vif.drv_cb.fn_3_ie           <= req.fn_3_ie;
        vif.drv_cb.mem_wr_ie         <= req.mem_wr_ie;
        vif.drv_cb.mem_r_ie          <= req.mem_r_ie;
        vif.drv_cb.alu_src_ie        <= req.alu_src_ie;
        vif.drv_cb.alu_ctrl_ie       <= req.alu_ctrl_ie;
        vif.drv_cb.result_src_ie     <= req.result_src_ie;
        vif.drv_cb.rd_1_ie           <= req.rd_1_ie;
        vif.drv_cb.rd_2_ie           <= req.rd_2_ie;
        vif.drv_cb.pc_out_ie         <= req.pc_out_ie;
        vif.drv_cb.imm_ex_ie         <= req.imm_ex_ie;
        vif.drv_cb.pc_next_ie        <= req.pc_next_ie;
        vif.drv_cb.inst_decoder_mret <= req.inst_decoder_mret;
        vif.drv_cb.trap_taken        <= req.trap_taken;
        vif.drv_cb.fw_1              <= req.fw_1;
        vif.drv_cb.fw_2              <= req.fw_2;
        vif.drv_cb.csr_rdata         <= req.csr_rdata;
    endtask

endclass : ex_driver

//=====================================================================
// ex_axi_driver -- Agent 2 responder driver (AXI4-Lite slave side).
//
// FIX (prior revision): run_phase() previously raced the read-wait and
// write-wait branches against each other with fork/join_any + disable
// fork. AR and AW/W are independent AXI channels and can legitimately
// be asserted concurrently; whichever branch's handle_*() task
// completed first "won" join_any, and disable fork then killed the
// OTHER branch immediately, even mid-handshake. Fixed by giving the
// read and write channels their own persistent forever loops running
// under join_none, so neither can ever kill the other mid-handshake.
//=====================================================================
class ex_axi_driver extends uvm_driver #(ex_axi_seq_item);

    `uvm_component_utils(ex_axi_driver)

    virtual ExecuteStage_axi_if.RESPONDER vif;

    // simple word-addressed memory model, default 0 for unwritten words
    bit [31:0] mem[bit [31:0]];

    uvm_analysis_port #(ex_axi_out_txn) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual ExecuteStage_axi_if.RESPONDER)::get(this, "", "vif", vif))
            `uvm_fatal("EX_AXI_DRV", "virtual interface ExecuteStage_axi_if.RESPONDER not set")
    endfunction

    task run_phase(uvm_phase phase);
        drive_idle();
        wait (vif.rst_n === 1'b1);
        fork
            forever begin
                @(vif.rsp_cb iff vif.rsp_cb.arvalid);
                handle_read();
            end
            forever begin
                @(vif.rsp_cb iff (vif.rsp_cb.awvalid || vif.rsp_cb.wvalid));
                handle_write();
            end
        join_none
    endtask

    task drive_idle();
        vif.rsp_cb.arready <= 1'b0;
        vif.rsp_cb.rdata   <= '0;
        vif.rsp_cb.rresp   <= AXI_OKAY;
        vif.rsp_cb.rvalid  <= 1'b0;
        vif.rsp_cb.awready <= 1'b0;
        vif.rsp_cb.wready  <= 1'b0;
        vif.rsp_cb.bresp   <= AXI_OKAY;
        vif.rsp_cb.bvalid  <= 1'b0;
    endtask

    // ---------------------------------------------------------------
    // Read channel: AR -> R
    // ---------------------------------------------------------------
    task handle_read();
        ex_axi_seq_item cfg;
        bit [31:0] addr;
        int unsigned waits;

        seq_item_port.get_next_item(cfg);
        $display("[DRV][%0t] handle_read got cfg: ar_lat=%0d r_lat=%0d rresp=%s",
                  $time, cfg.ar_ready_latency, cfg.r_valid_latency, cfg.rresp.name());
        repeat (cfg.ar_ready_latency) @(vif.rsp_cb);
        vif.rsp_cb.arready <= 1'b1;
         $display("[DRV][%0t] driving arready=1 (ar_ready_latency was %0d)", $time, cfg.ar_ready_latency);
        @(vif.rsp_cb);
        addr = vif.rsp_cb.araddr;
        vif.rsp_cb.arready <= 1'b0;
        $display("[DRV][%0t] AR handshake sampled, addr=0x%0h, dropping arready", $time, addr);
        repeat (cfg.r_valid_latency) @(vif.rsp_cb);
        vif.rsp_cb.rdata  <= cfg.override_rdata ? cfg.rdata_override
                                                 : mem.exists(addr) ? mem[addr] : 32'h0000_0000;
        vif.rsp_cb.rresp  <= 2'(cfg.rresp);
        vif.rsp_cb.rvalid <= 1'b1;
          $display("[DRV][%0t] driving rvalid=1 rresp=%s (r_valid_latency was %0d)",
                  $time, cfg.rresp.name(), cfg.r_valid_latency);
        waits = cfg.r_valid_latency;
        do begin
            @(vif.rsp_cb);
        end while (!vif.rsp_cb.rready);
        vif.rsp_cb.rvalid <= 1'b0;
         $display("[DRV][%0t] R handshake sampled, dropping rvalid", $time);

        publish(ex_axi_out_txn::AXI_TXN_READ, addr,
                cfg.override_rdata ? cfg.rdata_override : (mem.exists(addr) ? mem[addr] : 32'h0),
                4'h0, cfg.rresp, cfg.ar_ready_latency + cfg.r_valid_latency);

        seq_item_port.item_done();
    endtask

    // ---------------------------------------------------------------
    // Write channel: AW/W -> B
    // ---------------------------------------------------------------
    task handle_write();
        ex_axi_seq_item cfg;
        bit [31:0] addr, wdata;
        bit [3:0]  strb;
        bit got_aw, got_w;

        seq_item_port.get_next_item(cfg);
          $display("[DRV][%0t] handle_write got cfg: aw_lat=%0d w_lat=%0d b_lat=%0d bresp=%s",
                  $time, cfg.aw_ready_latency, cfg.w_ready_latency, cfg.b_valid_latency, cfg.bresp.name());
        got_aw = 1'b0; got_w = 1'b0;
        fork
            begin
                repeat (cfg.aw_ready_latency) @(vif.rsp_cb);
                vif.rsp_cb.awready <= 1'b1;
                @(vif.rsp_cb);
                addr = vif.rsp_cb.awaddr;
                vif.rsp_cb.awready <= 1'b0;
                got_aw = 1'b1;
            end
            begin
                repeat (cfg.w_ready_latency) @(vif.rsp_cb);
                vif.rsp_cb.wready <= 1'b1;
                @(vif.rsp_cb);
                wdata = vif.rsp_cb.wdata;
                strb  = vif.rsp_cb.wstrb;
                vif.rsp_cb.wready <= 1'b0;
                got_w = 1'b1;
            end
        join

        // apply byte-lane write into the memory model
        begin
            bit [31:0] cur = mem.exists(addr) ? mem[addr] : 32'h0;
            for (int b = 0; b < 4; b++)
                if (strb[b]) cur[b*8 +: 8] = wdata[b*8 +: 8];
            mem[addr] = cur;
        end
          $display("[DRV][%0t] both AW/W handshakes done, addr=0x%0h wdata=0x%0h strb=%0b", $time, addr, wdata, strb);

        repeat (cfg.b_valid_latency) @(vif.rsp_cb);
        vif.rsp_cb.bresp  <= 2'(cfg.bresp);
        vif.rsp_cb.bvalid <= 1'b1;
         $display("[DRV][%0t] driving bvalid=1 bresp=%s (b_valid_latency was %0d)", $time, cfg.bresp.name(), cfg.b_valid_latency);
        do begin
            @(vif.rsp_cb);
        end while (!vif.rsp_cb.bready);
        vif.rsp_cb.bvalid <= 1'b0;
         $display("[DRV][%0t] B handshake sampled, dropping bvalid", $time);
        publish(ex_axi_out_txn::AXI_TXN_WRITE, addr, wdata, strb, cfg.bresp,
                cfg.aw_ready_latency + cfg.w_ready_latency + cfg.b_valid_latency);

        seq_item_port.item_done();
    endtask

    function void publish(ex_axi_out_txn::kind_e kind, bit [31:0] addr,
                           bit [31:0] data, bit [3:0] wstrb,
                           axi_resp_e resp, int unsigned waits);
        ex_axi_out_txn t = ex_axi_out_txn::type_id::create("t");
        t.kind        = kind;
        t.addr        = addr;
        t.data        = data;
        t.wstrb       = wstrb;
        t.resp        = resp;
        t.wait_states = waits;
        ap.write(t);
    endfunction

endclass : ex_axi_driver
