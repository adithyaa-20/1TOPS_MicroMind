class boot_rom_monitor extends uvm_monitor;

    `uvm_component_utils(boot_rom_monitor)

    virtual boot_rom_if.monitor_mp vif;

    uvm_analysis_port #(axi_seq_item_base) ap;

    mailbox #(logic [31:0]) ar_queue;

    mailbox #(int unsigned) ar_depth_queue;

    int unsigned reads_outstanding  = 0;
    bit          write_txn_active   = 0;

    function new(string name = "boot_rom_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap             = new("ap", this);
        ar_queue       = new();
        ar_depth_queue = new();
        if (!uvm_config_db #(virtual boot_rom_if.monitor_mp)::get(
                this, "", "vif", vif))
            `uvm_fatal("MONITOR", "Could not get vif from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        @(posedge vif.clk iff vif.rst_n === 1'b1);
        repeat(2) @(vif.monitor_cb);

        fork
            watch_ar();
            watch_r();
            watch_writes();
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
        int unsigned delay_count = 0;
        axi_rd_seq_item item;
        forever begin
            @(vif.monitor_cb);
            if (vif.monitor_cb.rvalid) begin
                if (vif.monitor_cb.rready) begin
                    ar_queue.get(addr);
                    ar_depth_queue.get(depth);
                    reads_outstanding--;

                    item = axi_rd_seq_item::type_id::create("mon_rd");
                    item.txn_type       = axi_seq_item_base::READ;
                    item.araddr         = addr;
                    item.rdata          = vif.monitor_cb.rdata;
                    item.rresp          = vif.monitor_cb.rresp;
                    item.pipeline_depth = depth;
                    item.concurrent_rw  = write_txn_active;
                    item.rready_delay   = (delay_count > 0) ? delay_count - 1 : 0;

                    `uvm_info("MON_R",
                        $sformatf("R  consumed: addr=0x%08h data=0x%08h resp=%02b delay=%0d",
                                  addr, item.rdata, item.rresp, delay_count), UVM_MEDIUM)

                    ap.write(item);
                    delay_count = 0;
                end else begin
                    delay_count++;
                end
            end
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

            begin
                int unsigned b_delay_count = 0;
                forever begin
                    logic [31:0] aw_addr, wd;
                    logic [3:0]  ws;
                    time         aw_t, w_t;
                    axi_wr_seq_item item;

                    @(vif.monitor_cb);
                    if (vif.monitor_cb.bvalid) begin
                        if (vif.monitor_cb.bready) begin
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
                            item.bready_delay  = (b_delay_count > 2) ? b_delay_count - 3 : 0;
                            item.aw_first = (aw_t < w_t) ? 1'b1 :
                                             (w_t < aw_t) ? 1'b0 : 1'bx;

                            write_txn_active = 1'b0;
                            b_delay_count = 0;

                            `uvm_info("MON_B",
                                $sformatf("B  consumed: addr=0x%08h data=0x%08h bresp=%02b delay=%0d",
                                          aw_addr, wd, item.bresp, item.bready_delay), UVM_MEDIUM)

                            ap.write(item);
                        end else begin
                            b_delay_count++;
                        end
                    end
                end
            end
        join
    endtask

endclass : boot_rom_monitor
