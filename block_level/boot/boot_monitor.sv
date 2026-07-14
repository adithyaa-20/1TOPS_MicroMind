class boot_rom_monitor extends uvm_monitor;

    `uvm_component_utils(boot_rom_monitor)

    virtual boot_rom_if.monitor_mp vif;

    // Analysis port — complete observed transactions to scoreboard + coverage
    uvm_analysis_port #(axi_seq_item_base) ap;

    // Mailbox: AR address FIFO — preserves read request order
    mailbox #(logic [31:0]) ar_queue;
    // Paired mailbox: how many reads were outstanding (including the one
    // just accepted) at the moment each AR was pushed. Lets coverage derive
    // real pipeline depth (1 = went in alone, 2 = both slots occupied).
    mailbox #(int unsigned) ar_depth_queue;

    // Real-time in-flight counters, used to derive obs_concurrent_rw.
    int unsigned reads_outstanding  = 0;
    bit          write_txn_active   = 0; // driver never pipelines writes, so a flag suffices

    function new(string name = "boot_rom_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap             = new("ap", this);
        ar_queue       = new(); // unbounded mailbox — FIFO semantics
        ar_depth_queue = new();
        if (!uvm_config_db #(virtual boot_rom_if.monitor_mp)::get(
                this, "", "vif", vif))
            `uvm_fatal("MONITOR", "Could not get vif from config DB")
    endfunction


    task run_phase(uvm_phase phase);
        @(posedge vif.clk iff vif.rst_n === 1'b1);
        repeat(2) @(vif.monitor_cb);

        fork
            watch_ar();      // AR handshake → ar_queue
            watch_r();       // R  handshake → scoreboard (read item)
            watch_writes();  // AW + W + B   → scoreboard (write item)
        join
    endtask

    task watch_ar();
        forever begin
            @(vif.monitor_cb iff (vif.monitor_cb.arvalid && vif.monitor_cb.arready));
            reads_outstanding++;
            ar_queue.put(vif.monitor_cb.araddr);
            ar_depth_queue.put(reads_outstanding);
            `uvm_info("MON_AR",
                $sformatf("AR accepted: addr=0x%08h (queue depth=%0d)",
                          vif.monitor_cb.araddr, ar_queue.num()), UVM_HIGH)
        end
    endtask


    task watch_r();
        logic [31:0] addr;
        int unsigned depth;
        axi_rd_seq_item item;
        forever begin
            @(vif.monitor_cb iff (vif.monitor_cb.rvalid && vif.monitor_cb.rready));
            ar_queue.get(addr);        // Matching AR address (FIFO order)
            ar_depth_queue.get(depth); // Pipeline depth at that AR's accept time
            reads_outstanding--;

            item = axi_rd_seq_item::type_id::create("mon_rd");
            item.txn_type       = axi_seq_item_base::READ;
            item.araddr         = addr;
            item.rdata          = vif.monitor_cb.rdata;
            item.rresp          = vif.monitor_cb.rresp;
            item.pipeline_depth = depth;
            item.concurrent_rw  = write_txn_active;

            `uvm_info("MON_R",
                $sformatf("R  consumed: addr=0x%08h data=0x%08h resp=%02b",
                          addr, item.rdata, item.rresp), UVM_MEDIUM)

            ap.write(item);
        end
    endtask

    task watch_writes();
        mailbox #(logic [31:0]) aw_mb = new();
        mailbox #(logic [31:0]) w_data_mb = new();
        mailbox #(logic [3:0])  w_strb_mb = new();
        mailbox #(time)         aw_time_mb = new();
        mailbox #(time)         w_time_mb = new();

        fork
            forever begin
                @(vif.monitor_cb iff (vif.monitor_cb.awvalid && vif.monitor_cb.awready));
                write_txn_active = 1'b1;
                aw_time_mb.put($time);
                aw_mb.put(vif.monitor_cb.awaddr);
                `uvm_info("MON_AW",
                    $sformatf("AW accepted: addr=0x%08h", vif.monitor_cb.awaddr), UVM_HIGH)
            end

            forever begin
                @(vif.monitor_cb iff (vif.monitor_cb.wvalid && vif.monitor_cb.wready));
                write_txn_active = 1'b1;
                w_time_mb.put($time);
                w_data_mb.put(vif.monitor_cb.wdata);
                w_strb_mb.put(vif.monitor_cb.wstrb);
                `uvm_info("MON_W",
                    $sformatf("W  accepted: data=0x%08h strb=0x%01h",
                              vif.monitor_cb.wdata, vif.monitor_cb.wstrb), UVM_HIGH)
            end

            forever begin
                logic [31:0] aw_addr, wd;
                logic [3:0]  ws;
                time         aw_t, w_t;
                axi_wr_seq_item item;

                @(vif.monitor_cb iff (vif.monitor_cb.bvalid && vif.monitor_cb.bready));

                aw_mb.get(aw_addr);
                w_data_mb.get(wd);
                w_strb_mb.get(ws);
                aw_time_mb.get(aw_t);
                w_time_mb.get(w_t);

                item = axi_wr_seq_item::type_id::create("mon_wr");
                item.txn_type      = axi_seq_item_base::WRITE;
                item.awaddr        = aw_addr;
                item.wdata         = wd;
                item.wstrb         = ws;
                item.bresp         = vif.monitor_cb.bresp;
                item.concurrent_rw = (reads_outstanding > 0);
                // Real bus-observed ordering, not the driver's requested
                // intent — validates what actually happened on the bus.
                item.aw_first = (aw_t < w_t) ? 1'b1 :
                                 (w_t < aw_t) ? 1'b0 : 1'bx;

                write_txn_active = 1'b0;

                `uvm_info("MON_B",
                    $sformatf("B  consumed: addr=0x%08h data=0x%08h bresp=%02b",
                              aw_addr, wd, item.bresp), UVM_MEDIUM)

                ap.write(item);
            end
        join
    endtask

endclass : boot_rom_monitor
