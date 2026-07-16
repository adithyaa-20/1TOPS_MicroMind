class boot_rom_driver extends uvm_driver #(axi_seq_item_base);

    `uvm_component_utils(boot_rom_driver)

    virtual boot_rom_if.master_mp vif;

    mailbox #(axi_rd_seq_item) rd_mbx;

    function new(string name = "boot_rom_driver", uvm_component parent = null);
        super.new(name, parent);
        rd_mbx = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual boot_rom_if.master_mp)::get(
                this, "", "vif", vif))
            `uvm_fatal("DRIVER", "Could not get vif from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        axi_seq_item_base item;
        idle_signals();

        @(posedge vif.clk iff vif.rst_n === 1'b1);
        repeat(2) @(vif.master_cb);

        fork
            forever begin
                axi_rd_seq_item rd;
                rd_mbx.get(rd);
                complete_read(rd);
            end
        join_none

        forever begin
            seq_item_port.get_next_item(item);
            if (item.txn_type == axi_seq_item_base::READ) begin
                axi_rd_seq_item rd;
                if (!$cast(rd, item))
                    `uvm_fatal("DRIVER", "Cast to axi_rd_seq_item failed")
                drive_read_ar(rd);
                rd_mbx.put(rd);
                seq_item_port.item_done();
            end else begin
                axi_wr_seq_item wr;
                if (!$cast(wr, item))
                    `uvm_fatal("DRIVER", "Cast to axi_wr_seq_item failed")
                drive_write(wr);
                seq_item_port.item_done();
            end
        end
    endtask

    task drive_read_ar(axi_rd_seq_item item);
        vif.master_cb.araddr  <= item.araddr;
        vif.master_cb.arprot  <= item.arprot;
        vif.master_cb.arvalid <= 1'b1;

        @(vif.master_cb iff vif.master_cb.arready === 1'b1);
        @(vif.master_cb);
        vif.master_cb.arvalid <= 1'b0;
        vif.master_cb.araddr  <= '0;
        @(vif.master_cb);

    endtask

    task complete_read(axi_rd_seq_item item);
        @(vif.master_cb iff vif.master_cb.rvalid === 1'b1);

        if (item.rready_delay > 0)
            repeat(item.rready_delay) @(vif.master_cb);

        vif.master_cb.rready <= 1'b1;
        item.rdata = vif.master_cb.rdata;
        item.rresp = vif.master_cb.rresp;

        @(vif.master_cb);
        vif.master_cb.rready <= 1'b0;

        `uvm_info("DRIVER",
            $sformatf("READ:  addr=0x%08h data=0x%08h resp=%02b delay=%0d",
                      item.araddr, item.rdata, item.rresp, item.rready_delay), UVM_HIGH)
    endtask

    task drive_write(axi_wr_seq_item item);
        if (item.aw_first === 1'bx) begin

            fork
                drive_aw(item);
                drive_w(item);
            join
        end else if (item.aw_first) begin

            drive_aw(item);
            drive_w(item);
        end else begin

            drive_w(item);
            drive_aw(item);
        end

        @(vif.master_cb iff vif.master_cb.bvalid === 1'b1);
        if (item.bready_delay > 0)
            repeat(item.bready_delay) @(vif.master_cb);

        vif.master_cb.bready <= 1'b1;
        item.bresp = vif.master_cb.bresp;

        @(vif.master_cb);
        vif.master_cb.bready <= 1'b0;

        `uvm_info("DRIVER",
            $sformatf("WRITE: addr=0x%08h data=0x%08h bresp=%02b aw_first=%0b",
                      item.awaddr, item.wdata, item.bresp, item.aw_first), UVM_HIGH)
    endtask

    task drive_aw(axi_wr_seq_item item);
        vif.master_cb.awaddr  <= item.awaddr;
        vif.master_cb.awprot  <= item.awprot;
        vif.master_cb.awvalid <= 1'b1;
        @(vif.master_cb iff vif.master_cb.awready === 1'b1);
        @(vif.master_cb);
        vif.master_cb.awvalid <= 1'b0;
        vif.master_cb.awaddr  <= '0;
    endtask

    task drive_w(axi_wr_seq_item item);
        vif.master_cb.wdata   <= item.wdata;
        vif.master_cb.wstrb   <= item.wstrb;
        vif.master_cb.wvalid  <= 1'b1;
        @(vif.master_cb iff vif.master_cb.wready === 1'b1);
        @(vif.master_cb);
        vif.master_cb.wvalid  <= 1'b0;
        vif.master_cb.wdata   <= '0;
        vif.master_cb.wstrb   <= '0;
    endtask

    task idle_signals();
        vif.master_cb.araddr  <= '0;
        vif.master_cb.arprot  <= '0;
        vif.master_cb.arvalid <= 1'b0;
        vif.master_cb.rready  <= 1'b0;
        vif.master_cb.awaddr  <= '0;
        vif.master_cb.awprot  <= '0;
        vif.master_cb.awvalid <= 1'b0;
        vif.master_cb.wdata   <= '0;
        vif.master_cb.wstrb   <= '0;
        vif.master_cb.wvalid  <= 1'b0;
        vif.master_cb.bready  <= 1'b0;
    endtask

    task directed_race_test();
        logic [31:0] a_data, b_data;
        logic [1:0]  a_resp, b_resp;

        @(posedge vif.clk iff vif.rst_n === 1'b1);
        repeat(2) @(vif.master_cb);

        vif.master_cb.araddr  <= 32'h0000_0000;
        vif.master_cb.arprot  <= 3'b000;
        vif.master_cb.arvalid <= 1'b1;
        @(vif.master_cb iff vif.master_cb.arready === 1'b1);
        @(vif.master_cb);
        vif.master_cb.arvalid <= 1'b0;
        vif.master_cb.araddr  <= '0;

        @(vif.master_cb iff vif.master_cb.rvalid === 1'b1);

        vif.master_cb.rready  <= 1'b1;
        vif.master_cb.araddr  <= 32'h0000_0004;
        vif.master_cb.arprot  <= 3'b000;
        vif.master_cb.arvalid <= 1'b1;

        a_data = vif.master_cb.rdata;
        a_resp = vif.master_cb.rresp;

        @(vif.master_cb);
        vif.master_cb.rready <= 1'b0;

        @(vif.master_cb iff vif.master_cb.arready === 1'b1);
        @(vif.master_cb);
        vif.master_cb.arvalid <= 1'b0;
        vif.master_cb.araddr  <= '0;

        @(vif.master_cb iff vif.master_cb.rvalid === 1'b1);
        vif.master_cb.rready <= 1'b1;
        b_data = vif.master_cb.rdata;
        b_resp = vif.master_cb.rresp;
        @(vif.master_cb);
        vif.master_cb.rready <= 1'b0;

        `uvm_info("RACE_TEST",
            $sformatf("Race window: A(addr=0x0)=0x%08h/%02b  B(addr=0x4)=0x%08h/%02b",
                      a_data, a_resp, b_data, b_resp), UVM_LOW)
    endtask

endclass : boot_rom_driver
