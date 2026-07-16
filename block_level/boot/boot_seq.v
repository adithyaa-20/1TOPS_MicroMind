class boot_rom_reset_sanity_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_reset_sanity_seq)
    function new(string name = "boot_rom_reset_sanity_seq"); super.new(name); endfunction
    task body();
        `uvm_info("SEQ_TC01", "Sanity: observing idle state post-reset", UVM_LOW)
        #100;
    endtask
endclass : boot_rom_reset_sanity_seq

class boot_rom_single_read_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_single_read_seq)
    int unsigned addr_width = 10;
    logic [31:0] target_addr = 32'h0;
    function new(string name = "boot_rom_single_read_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        item = axi_rd_seq_item::type_id::create("rd_item");
        start_item(item);
        if (!item.randomize() with {
            araddr       == target_addr;
            rready_delay == 0;
        }) `uvm_fatal("SEQ_TC02", "Randomize failed")
        finish_item(item);
        `uvm_info("SEQ_TC02", item.convert2string(), UVM_MEDIUM)
    endtask
endclass : boot_rom_single_read_seq

class boot_rom_full_rom_read_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_full_rom_read_seq)
    int unsigned addr_width = 10;
    function new(string name = "boot_rom_full_rom_read_seq"); super.new(name); endfunction
    task body();
        int unsigned depth = (1 << addr_width);
        axi_rd_seq_item item;
        for (int i = 0; i < depth; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("rd_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                araddr       == (i * 4);
                rready_delay == 0;
            }) `uvm_fatal("SEQ_TC04", "Randomize failed")
            finish_item(item);
        end
        `uvm_info("SEQ_TC04", $sformatf("Completed sequential read of all %0d words", depth), UVM_LOW)
    endtask
endclass : boot_rom_full_rom_read_seq

class boot_rom_rvalid_stability_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_rvalid_stability_seq)
    int unsigned stall_cycles = 5;
    function new(string name = "boot_rom_rvalid_stability_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        item = axi_rd_seq_item::type_id::create("stall_rd");
        start_item(item);
        if (!item.randomize() with {
            araddr[31:12] == 20'h0;
            araddr[1:0]   == 2'b00;
        }) `uvm_fatal("SEQ_TC06", "Randomize failed")
        item.rready_delay = stall_cycles;
        finish_item(item);
        `uvm_info("SEQ_TC06", $sformatf("Stall read: %0d cycles", stall_cycles), UVM_MEDIUM)
    endtask
endclass : boot_rom_rvalid_stability_seq

class boot_rom_pipeline_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_pipeline_seq)
    int unsigned scenario = 0;
    function new(string name = "boot_rom_pipeline_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item ar1, ar2, ar3;
        ar1 = axi_rd_seq_item::type_id::create("ar1");
        start_item(ar1);
        if (!ar1.randomize() with {
            araddr       == 32'h0000_0000;
            rready_delay == 5;
        }) `uvm_fatal("SEQ_PIPE", "ar1 failed")
        finish_item(ar1);
        ar2 = axi_rd_seq_item::type_id::create("ar2");
        start_item(ar2);
        if (!ar2.randomize() with {
            araddr       == 32'h0000_0004;
            rready_delay == 0;
        }) `uvm_fatal("SEQ_PIPE", "ar2 failed")
        finish_item(ar2);
        if (scenario == 1 || scenario == 2) begin
            ar3 = axi_rd_seq_item::type_id::create("ar3");
            start_item(ar3);
            if (!ar3.randomize() with {
                araddr       == 32'h0000_0008;
                rready_delay == 0;
            }) `uvm_fatal("SEQ_PIPE", "ar3 failed")
            finish_item(ar3);
        end
        `uvm_info("SEQ_PIPE", $sformatf("Pipeline scenario %0d complete", scenario), UVM_LOW)
    endtask
endclass : boot_rom_pipeline_seq

class boot_rom_oob_read_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_oob_read_seq)
    int unsigned num_oob = 4;
    function new(string name = "boot_rom_oob_read_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        logic [19:0] region_targets[3] = '{20'h0080, 20'h0800, 20'h8000};

        foreach (region_targets[i]) begin
            item = axi_rd_seq_item::type_id::create($sformatf("oob_region_%0d", i));
            item.in_range_c.constraint_mode(0);
            start_item(item);
            if (!item.randomize() with {
                araddr[31:12] == region_targets[i];
                araddr[1:0]   == 2'b00;
                rready_delay  == 0;
            }) `uvm_fatal("SEQ_OOB", "Region-targeted randomize failed")
            item.in_range_c.constraint_mode(1);
            finish_item(item);
            `uvm_info("SEQ_OOB", $sformatf("OOB region hit: addr=0x%08h", item.araddr), UVM_MEDIUM)
        end
        for (int i = 0; i < num_oob; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("oob_%0d", i));

        item.in_range_c.constraint_mode(0);
        start_item(item);
        if (!item.randomize() with {
                araddr[31:12] != 20'h0;
                araddr[1:0]   == 2'b00;
                rready_delay  == 0;
        }) `uvm_fatal("SEQ_OOB", "OOB randomize failed")
        item.in_range_c.constraint_mode(1);
            finish_item(item);
            `uvm_info("SEQ_OOB", $sformatf("OOB read: addr=0x%08h", item.araddr), UVM_MEDIUM)
        end
        item = axi_rd_seq_item::type_id::create("in_range_strict");
        start_item(item);
        if (!item.randomize() with {
            araddr[31:12] == 20'h0;
            araddr[1:0]   == 2'b00;
            rready_delay  == 0;
        }) `uvm_fatal("SEQ_OOB", "in-range randomize failed")
        finish_item(item);
    endtask
endclass : boot_rom_oob_read_seq

class boot_rom_byte_offset_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_byte_offset_seq)
    function new(string name = "boot_rom_byte_offset_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        item = axi_rd_seq_item::type_id::create("byte_off");
        start_item(item);
        void'(item.randomize());
        item.araddr[1:0] = 2'b01;
        finish_item(item);
        `uvm_info("SEQ_TC14", $sformatf("Byte-offset read: addr=0x%08h", item.araddr), UVM_MEDIUM)
    endtask
endclass : boot_rom_byte_offset_seq

class boot_rom_directed_write_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_directed_write_seq)
    int unsigned ordering = 2;
    function new(string name = "boot_rom_directed_write_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        item = axi_wr_seq_item::type_id::create("wr_item");
        start_item(item);
        case (ordering)
            0: begin
                if (!item.randomize() with { aw_first == 1; bready_delay == 0; })
                    `uvm_fatal("SEQ_WR", "AW-first randomize failed")
            end
            1: begin
                if (!item.randomize() with { aw_first == 0; bready_delay == 0; })
                    `uvm_fatal("SEQ_WR", "W-first randomize failed")
            end
            2: begin
                if (!item.randomize() with { bready_delay == 0; })
                    `uvm_fatal("SEQ_WR", "Simultaneous randomize failed")
                item.aw_first = 1'bx;
            end
        endcase
        finish_item(item);
        `uvm_info("SEQ_WR", item.convert2string(), UVM_MEDIUM)
    endtask
endclass : boot_rom_directed_write_seq

class boot_rom_write_integrity_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_write_integrity_seq)
    function new(string name = "boot_rom_write_integrity_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item wr;
        axi_rd_seq_item rd;
        logic [31:0] test_addr = 32'h0000_0000;
        wr = axi_wr_seq_item::type_id::create("integrity_wr");
        start_item(wr);
        if (!wr.randomize() with {
            awaddr       == test_addr;
            wdata        == 32'hDEAD_BEEF;
            bready_delay == 0;
        }) `uvm_fatal("SEQ_TC18", "Write randomize failed")
        finish_item(wr);
        rd = axi_rd_seq_item::type_id::create("integrity_rd");
        start_item(rd);
        if (!rd.randomize() with {
            araddr       == test_addr;
            rready_delay == 0;
        }) `uvm_fatal("SEQ_TC18", "Read randomize failed")
        finish_item(rd);
        `uvm_info("SEQ_TC18", "Write-then-read integrity check sent", UVM_LOW)
    endtask
endclass : boot_rom_write_integrity_seq

class boot_rom_write_bpress_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_write_bpress_seq)
    int unsigned hold_cycles = 10;
    function new(string name = "boot_rom_write_bpress_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        item = axi_wr_seq_item::type_id::create("bpress_wr");
        start_item(item);
        if (!item.randomize())
                `uvm_fatal("SEQ_TC19", "Randomize failed")
                item.bready_delay = hold_cycles;
                finish_item(item);
        `uvm_info("SEQ_TC19", $sformatf("BREADY held for %0d cycles", hold_cycles), UVM_MEDIUM)
    endtask
endclass : boot_rom_write_bpress_seq

class boot_rom_back2back_write_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_back2back_write_seq)
    int unsigned num_writes = 3;
    function new(string name = "boot_rom_back2back_write_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        for (int i = 0; i < num_writes; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("b2b_wr_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                bready_delay == 0;
            }) `uvm_fatal("SEQ_TC20", "Randomize failed")
            finish_item(item);
        end
        `uvm_info("SEQ_TC20", $sformatf("%0d back-to-back writes done", num_writes), UVM_LOW)
    endtask
endclass : boot_rom_back2back_write_seq

class boot_rom_write_any_addr_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_write_any_addr_seq)
    function new(string name = "boot_rom_write_any_addr_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        logic [31:0] addrs[10] = '{
            32'h0000_0000, 32'h0000_0004, 32'h0000_0008, 32'h0000_000C,
            32'h0000_0010, 32'h0000_0100, 32'h0000_0400, 32'h0000_0FFC,
            32'hFFFF_0000, 32'h1000_0000
        };
        foreach (addrs[i]) begin
            item = axi_wr_seq_item::type_id::create($sformatf("any_wr_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                awaddr       == addrs[i];
                bready_delay == 0;
            }) `uvm_fatal("SEQ_TC21", "Randomize failed")
            finish_item(item);
        end
    endtask
endclass : boot_rom_write_any_addr_seq

class boot_rom_concurrent_rw_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_concurrent_rw_seq)
    int unsigned num_pairs = 4;
    function new(string name = "boot_rom_concurrent_rw_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item rd;
        axi_wr_seq_item wr;
        for (int i = 0; i < num_pairs; i++) begin
            rd = axi_rd_seq_item::type_id::create($sformatf("conc_rd_%0d", i));
            start_item(rd);
            if (!rd.randomize() with {
                araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
                rready_delay  == 0;
            }) `uvm_fatal("SEQ_TC23", "Read randomize failed")
            finish_item(rd);
            wr = axi_wr_seq_item::type_id::create($sformatf("conc_wr_%0d", i));
            start_item(wr);
            if (!wr.randomize() with {
                bready_delay == 0;
            }) `uvm_fatal("SEQ_TC23", "Write randomize failed")
            finish_item(wr);
        end
        `uvm_info("SEQ_TC23", $sformatf("%0d concurrent R/W pairs done", num_pairs), UVM_LOW)
    endtask
endclass : boot_rom_concurrent_rw_seq

class boot_rom_random_read_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_random_read_seq)
    int unsigned num_reads = 1000;
    function new(string name = "boot_rom_random_read_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        for (int i = 0; i < num_reads; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("rand_rd_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                araddr[1:0]  == 2'b00;
                rready_delay inside {[0:5]};
            }) `uvm_fatal("SEQ_TC25", "Randomize failed")
            item.araddr[31:12] = $urandom();
            finish_item(item);
        end
        `uvm_info("SEQ_TC25", $sformatf("%0d random reads done", num_reads), UVM_LOW)
    endtask
endclass : boot_rom_random_read_seq

class boot_rom_random_write_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_random_write_seq)
    int unsigned num_writes = 1000;
    function new(string name = "boot_rom_random_write_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        for (int i = 0; i < num_writes; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("rand_wr_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                bready_delay inside {[0:3]};
            }) `uvm_fatal("SEQ_TC26", "Randomize failed")
            finish_item(item);
        end
        `uvm_info("SEQ_TC26", $sformatf("%0d random writes done", num_writes), UVM_LOW)
    endtask
endclass : boot_rom_random_write_seq

class boot_rom_random_mixed_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_random_mixed_seq)
    int unsigned num_txns = 10000;
    function new(string name = "boot_rom_random_mixed_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < num_txns; i++) begin
            if ($urandom_range(0,1)) begin
                axi_rd_seq_item rd = axi_rd_seq_item::type_id::create($sformatf("m_rd_%0d", i));
                start_item(rd);
                if (!rd.randomize() with { araddr[1:0] == 2'b00; rready_delay inside {[0:5]}; })
                    `uvm_fatal("SEQ_TC27", "Read randomize failed")
                finish_item(rd);
            end else begin
                axi_wr_seq_item wr = axi_wr_seq_item::type_id::create($sformatf("m_wr_%0d", i));
                start_item(wr);
                if (!wr.randomize() with { bready_delay inside {[0:3]}; })
                    `uvm_fatal("SEQ_TC27", "Write randomize failed")
                finish_item(wr);
            end
        end
        `uvm_info("SEQ_TC27", $sformatf("%0d mixed transactions done", num_txns), UVM_LOW)
    endtask
endclass : boot_rom_random_mixed_seq

class boot_rom_cr_pipeline_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_cr_pipeline_seq)
    int unsigned num_reads = 200;
    function new(string name = "boot_rom_cr_pipeline_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        for (int i = 0; i < num_reads; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("pipe_rd_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
                rready_delay  inside {[5:10]};
            }) `uvm_fatal("SEQ_TC28", "Randomize failed")
            finish_item(item);
        end
    endtask
endclass : boot_rom_cr_pipeline_seq

class boot_rom_cr_oob_heavy_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_cr_oob_heavy_seq)
    int unsigned num_reads = 200;
    function new(string name = "boot_rom_cr_oob_heavy_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        for (int i = 0; i < num_reads; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("oob_h_%0d", i));
            start_item(item);
            if (i % 2 == 0) begin
                item.in_range_c.constraint_mode(0);
                if (!item.randomize() with {
                    araddr[31:12] != 20'h0; araddr[1:0] == 2'b00; rready_delay == 0;
                }) `uvm_fatal("SEQ_TC29", "OOB randomize failed")
                item.in_range_c.constraint_mode(1);
            end else begin
                if (!item.randomize() with {
                    araddr[31:12] == 20'h0; araddr[1:0] == 2'b00; rready_delay == 0;
                }) `uvm_fatal("SEQ_TC29", "In-range randomize failed")
            end
            finish_item(item);
        end
    endtask
endclass : boot_rom_cr_oob_heavy_seq

class boot_rom_cr_write_order_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_cr_write_order_seq)
    int unsigned num_each = 5;
    function new(string name = "boot_rom_cr_write_order_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        for (int i = 0; i < num_each; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("aw_first_%0d", i));
            start_item(item);
            if (!item.randomize() with { aw_first == 1; bready_delay inside {[0:3]}; })
                `uvm_fatal("SEQ_TC30","AW-first failed")
            finish_item(item);
        end
        for (int i = 0; i < num_each; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("w_first_%0d", i));
            start_item(item);
            if (!item.randomize() with { aw_first == 0; bready_delay inside {[0:3]}; })
                `uvm_fatal("SEQ_TC30","W-first failed")
            finish_item(item);
        end
        `uvm_info("SEQ_TC30", "All write orderings exercised", UVM_LOW)
    endtask
endclass : boot_rom_cr_write_order_seq

class boot_rom_cr_bready_delay_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_cr_bready_delay_seq)
    int unsigned num_writes = 20;
    function new(string name = "boot_rom_cr_bready_delay_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        for (int i = 0; i < num_writes; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("brd_%0d", i));
            start_item(item);
            item.bready_delay_c.constraint_mode(0);
            if (!item.randomize() with {
                bready_delay inside {[1:25]};
            }) `uvm_fatal("SEQ_TC31","Randomize failed")
            item.bready_delay_c.constraint_mode(1);
            finish_item(item);
        end
    endtask
endclass : boot_rom_cr_bready_delay_seq

class boot_rom_corner_reset_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_corner_reset_seq)
    bit is_write = 0;
    function new(string name = "boot_rom_corner_reset_seq"); super.new(name); endfunction
    task body();
        if (!is_write) begin
            axi_rd_seq_item rd;
            rd = axi_rd_seq_item::type_id::create("reset_rd");
            start_item(rd);
            if (!rd.randomize() with {
                araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
            }) `uvm_fatal("SEQ_TC34","Randomize failed")
            rd.rready_delay = 20;
            finish_item(rd);
        end else begin
            axi_wr_seq_item wr;
            wr = axi_wr_seq_item::type_id::create("reset_wr");
            start_item(wr);
            if (!wr.randomize() with { aw_first == 1; bready_delay == 10; })
                `uvm_fatal("SEQ_TC35","Randomize failed")
            finish_item(wr);
        end
    endtask
endclass : boot_rom_corner_reset_seq

class boot_rom_corner_rready_never_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_corner_rready_never_seq)
    function new(string name = "boot_rom_corner_rready_never_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        item = axi_rd_seq_item::type_id::create("never_rready");
        start_item(item);
        if (!item.randomize() with {
            araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
        }) `uvm_fatal("SEQ_TC39","Randomize failed")
        item.rready_delay = 200;
        finish_item(item);
        `uvm_info("SEQ_TC39", "RREADY-never: RVALID should hold for 200 cycles", UVM_LOW)
    endtask
endclass : boot_rom_corner_rready_never_seq

class boot_rom_stress_read_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_stress_read_seq)
    int unsigned num_reads = 10000;
    int unsigned max_delay = 0;
    function new(string name = "boot_rom_stress_read_seq"); super.new(name); endfunction
    task body();
        axi_rd_seq_item item;
        for (int i = 0; i < num_reads; i++) begin
            item = axi_rd_seq_item::type_id::create($sformatf("stress_rd_%0d", i));
            start_item(item);
            item.rready_delay_c.constraint_mode(0);
            if (!item.randomize() with {
                araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
                rready_delay  inside {[0:max_delay]};
            }) `uvm_fatal("SEQ_TC53","Randomize failed")
            item.rready_delay_c.constraint_mode(1);
            finish_item(item);
        end
        `uvm_info("SEQ_TC53", $sformatf("Stress: %0d reads done", num_reads), UVM_LOW)
    endtask
endclass : boot_rom_stress_read_seq

class boot_rom_stress_write_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_stress_write_seq)
    int unsigned num_writes = 1000;
    function new(string name = "boot_rom_stress_write_seq"); super.new(name); endfunction
    task body();
        axi_wr_seq_item item;
        for (int i = 0; i < num_writes; i++) begin
            item = axi_wr_seq_item::type_id::create($sformatf("stress_wr_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                bready_delay == 0;
            }) `uvm_fatal("SEQ_TC55","Randomize failed")
            finish_item(item);
        end
        `uvm_info("SEQ_TC55", $sformatf("Stress write: %0d done", num_writes), UVM_LOW)
    endtask
endclass : boot_rom_stress_write_seq

class boot_rom_full_seq extends uvm_sequence #(axi_seq_item_base);
    `uvm_object_utils(boot_rom_full_seq)
    function new(string name = "boot_rom_full_seq"); super.new(name); endfunction
    task body();
        `uvm_info("FULL_SEQ", "=== Boot ROM Full Regression Sequence Start ===", UVM_LOW)

        begin boot_rom_reset_sanity_seq s = boot_rom_reset_sanity_seq::type_id::create("s1");
            s.start(m_sequencer); end

        begin
            axi_rd_seq_item iso_rd;
            #200;

            iso_rd = axi_rd_seq_item::type_id::create("iso_slots1_immediate");
            start_item(iso_rd);
            if (!iso_rd.randomize() with {
                araddr[31:12] == 20'h0; araddr[1:0] == 2'b00;
                rready_delay  == 0;
            }) `uvm_fatal("SEQ_ISO", "Isolated randomize failed")
            finish_item(iso_rd);
            #200;
        end

        begin boot_rom_single_read_seq s = boot_rom_single_read_seq::type_id::create("s2");
            s.target_addr = 32'h0; s.start(m_sequencer); end
        begin boot_rom_single_read_seq s = boot_rom_single_read_seq::type_id::create("s3");
            s.target_addr = 32'h0000_0FFC; s.start(m_sequencer); end

        begin boot_rom_full_rom_read_seq s = boot_rom_full_rom_read_seq::type_id::create("s4");
            s.start(m_sequencer); end

        begin boot_rom_rvalid_stability_seq s = boot_rom_rvalid_stability_seq::type_id::create("s6");
            s.stall_cycles = 5; s.start(m_sequencer); end
        begin boot_rom_rvalid_stability_seq s = boot_rom_rvalid_stability_seq::type_id::create("s10");
            s.stall_cycles = 50; s.start(m_sequencer); end

        begin boot_rom_pipeline_seq s = boot_rom_pipeline_seq::type_id::create("s7");
            s.scenario = 0; s.start(m_sequencer); end
        begin boot_rom_pipeline_seq s = boot_rom_pipeline_seq::type_id::create("s8");
            s.scenario = 1; s.start(m_sequencer); end

        begin boot_rom_oob_read_seq s = boot_rom_oob_read_seq::type_id::create("s11");
            s.start(m_sequencer); end

        begin boot_rom_directed_write_seq s = boot_rom_directed_write_seq::type_id::create("s15");
            s.ordering = 0; s.start(m_sequencer); end
        begin boot_rom_directed_write_seq s = boot_rom_directed_write_seq::type_id::create("s16");
            s.ordering = 1; s.start(m_sequencer); end
        begin boot_rom_directed_write_seq s = boot_rom_directed_write_seq::type_id::create("s17");
            s.ordering = 2; s.start(m_sequencer); end
        begin boot_rom_write_integrity_seq s = boot_rom_write_integrity_seq::type_id::create("s18");
            s.start(m_sequencer); end
        begin boot_rom_write_bpress_seq s = boot_rom_write_bpress_seq::type_id::create("s19");
            s.start(m_sequencer); end
        begin boot_rom_back2back_write_seq s = boot_rom_back2back_write_seq::type_id::create("s20");
            s.start(m_sequencer); end

        begin boot_rom_concurrent_rw_seq s = boot_rom_concurrent_rw_seq::type_id::create("s23");
            s.start(m_sequencer); end

        begin boot_rom_random_read_seq s = boot_rom_random_read_seq::type_id::create("s25");
            s.num_reads = 100; s.start(m_sequencer); end
        begin boot_rom_random_write_seq s = boot_rom_random_write_seq::type_id::create("s26");
            s.num_writes = 100; s.start(m_sequencer); end
        begin boot_rom_random_mixed_seq s = boot_rom_random_mixed_seq::type_id::create("s27");
            s.num_txns = 200; s.start(m_sequencer); end

        begin boot_rom_cr_pipeline_seq s = boot_rom_cr_pipeline_seq::type_id::create("s28");
            s.start(m_sequencer); end
        begin boot_rom_cr_oob_heavy_seq s = boot_rom_cr_oob_heavy_seq::type_id::create("s29");
            s.start(m_sequencer); end
        begin boot_rom_cr_write_order_seq s = boot_rom_cr_write_order_seq::type_id::create("s30");
            s.start(m_sequencer); end
        begin boot_rom_cr_bready_delay_seq s = boot_rom_cr_bready_delay_seq::type_id::create("s31");
            s.start(m_sequencer); end

        begin boot_rom_stress_read_seq s = boot_rom_stress_read_seq::type_id::create("s53");
            s.num_reads = 500; s.max_delay = 15; s.start(m_sequencer); end
        begin boot_rom_stress_write_seq s = boot_rom_stress_write_seq::type_id::create("s55");
            s.num_writes = 100; s.start(m_sequencer); end

        begin boot_rom_corner_reset_seq s = boot_rom_corner_reset_seq::type_id::create("s34");
            s.is_write = 0; s.start(m_sequencer); end
        begin boot_rom_corner_reset_seq s = boot_rom_corner_reset_seq::type_id::create("s35");
            s.is_write = 1; s.start(m_sequencer); end
        begin boot_rom_corner_rready_never_seq s = boot_rom_corner_rready_never_seq::type_id::create("s39");
            s.start(m_sequencer); end

        begin boot_rom_byte_offset_seq s = boot_rom_byte_offset_seq::type_id::create("s14");
            s.start(m_sequencer); end

        `uvm_info("FULL_SEQ", "=== Boot ROM Full Regression Sequence Done ===", UVM_LOW)
    endtask
endclass : boot_rom_full_seq
