class boot_rom_base_test extends uvm_test;

    `uvm_component_utils(boot_rom_base_test)

    boot_rom_env env;

    int ADDR_WIDTH        = 10;
    int ADDR_DECODE_CHECK = 0;

    function new(string name = "boot_rom_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = boot_rom_env::type_id::create("env", this);

        uvm_config_db #(int)::set(this, "env.scoreboard", "ADDR_WIDTH",        ADDR_WIDTH);
        uvm_config_db #(int)::set(this, "env.scoreboard", "ADDR_DECODE_CHECK", ADDR_DECODE_CHECK);
        uvm_config_db #(int)::set(this, "env.coverage",   "ADDR_WIDTH",        ADDR_WIDTH);
        uvm_config_db #(int)::set(this, "env.coverage",   "ADDR_DECODE_CHECK", ADDR_DECODE_CHECK);

        uvm_config_db #(string)::set(this, "env.scoreboard", "rom_init_file", "bootloader.hex");

        `uvm_info("BASE_TEST",
            $sformatf("Config: ADDR_WIDTH=%0d ADDR_DECODE_CHECK=%0d",
                      ADDR_WIDTH, ADDR_DECODE_CHECK), UVM_LOW)
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("BASE_TEST", "base test run_phase — subclass should override this", UVM_LOW)
        #50;
        phase.drop_objection(this);
    endtask

endclass : boot_rom_base_test

class boot_rom_sanity_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_sanity_test)

    function new(string name = "boot_rom_sanity_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        boot_rom_reset_sanity_seq seq;
        phase.raise_objection(this);
        seq = boot_rom_reset_sanity_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);

        env.scoreboard.check_bresp_at_reset(2'b10);
        #50;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_sanity_test

class boot_rom_read_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_read_test)

    function new(string name = "boot_rom_read_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc02
            boot_rom_single_read_seq s;
            s = boot_rom_single_read_seq::type_id::create("tc02");
            s.target_addr = 32'h0; s.start(env.agent.sequencer);
        end

        begin : tc03
            boot_rom_single_read_seq s;
            s = boot_rom_single_read_seq::type_id::create("tc03");
            s.target_addr = ((1 << ADDR_WIDTH) - 1) * 4;
            s.start(env.agent.sequencer);
        end

        begin : tc04
            boot_rom_full_rom_read_seq s;
            s = boot_rom_full_rom_read_seq::type_id::create("tc04");
            s.addr_width = ADDR_WIDTH; s.start(env.agent.sequencer);
        end

        begin : tc06
            boot_rom_rvalid_stability_seq s;
            s = boot_rom_rvalid_stability_seq::type_id::create("tc06");
            s.stall_cycles = 5; s.start(env.agent.sequencer);
        end

        begin : tc07_09
            boot_rom_pipeline_seq s;
            s = boot_rom_pipeline_seq::type_id::create("tc07_09");
            s.scenario = 1; s.start(env.agent.sequencer);
        end

        begin : tc10
            boot_rom_rvalid_stability_seq s;
            s = boot_rom_rvalid_stability_seq::type_id::create("tc10");
            s.stall_cycles = 50; s.start(env.agent.sequencer);
        end

        begin : tc11_13
            boot_rom_oob_read_seq s;
            s = boot_rom_oob_read_seq::type_id::create("tc11_13");
            s.num_oob = 4; s.start(env.agent.sequencer);
        end

        begin : tc14
            boot_rom_byte_offset_seq s;
            s = boot_rom_byte_offset_seq::type_id::create("tc14");
            s.start(env.agent.sequencer);
        end

        #200;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_read_test

class boot_rom_write_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_write_test)

    function new(string name = "boot_rom_write_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc15
            boot_rom_directed_write_seq s;
            s = boot_rom_directed_write_seq::type_id::create("tc15");
            s.ordering = 0; s.start(env.agent.sequencer);
        end

        begin : tc16
            boot_rom_directed_write_seq s;
            s = boot_rom_directed_write_seq::type_id::create("tc16");
            s.ordering = 1; s.start(env.agent.sequencer);
        end

        begin : tc17
            boot_rom_directed_write_seq s;
            s = boot_rom_directed_write_seq::type_id::create("tc17");
            s.ordering = 2; s.start(env.agent.sequencer);
        end

        begin : tc18
            boot_rom_write_integrity_seq s;
            s = boot_rom_write_integrity_seq::type_id::create("tc18");
            s.start(env.agent.sequencer);
        end

        begin : tc19
            boot_rom_write_bpress_seq s;
            s = boot_rom_write_bpress_seq::type_id::create("tc19");
            s.hold_cycles = 10; s.start(env.agent.sequencer);
        end

        begin : tc20
            boot_rom_back2back_write_seq s;
            s = boot_rom_back2back_write_seq::type_id::create("tc20");
            s.num_writes = 3; s.start(env.agent.sequencer);
        end

        begin : tc21
            boot_rom_write_any_addr_seq s;
            s = boot_rom_write_any_addr_seq::type_id::create("tc21");
            s.start(env.agent.sequencer);
        end

        env.scoreboard.check_bresp_at_reset(2'b10);

        #200;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_write_test

class boot_rom_concurrent_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_concurrent_test)

    function new(string name = "boot_rom_concurrent_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        boot_rom_concurrent_rw_seq seq;
        phase.raise_objection(this);
        seq = boot_rom_concurrent_rw_seq::type_id::create("seq");
        seq.num_pairs = 8;
        seq.start(env.agent.sequencer);
        #200;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_concurrent_test

class boot_rom_random_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_random_test)

    function new(string name = "boot_rom_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc25
            boot_rom_random_read_seq s;
            s = boot_rom_random_read_seq::type_id::create("tc25");
            s.num_reads = 1000; s.start(env.agent.sequencer);
        end

        begin : tc26
            boot_rom_random_write_seq s;
            s = boot_rom_random_write_seq::type_id::create("tc26");
            s.num_writes = 1000; s.start(env.agent.sequencer);
        end

        begin : tc27
            boot_rom_random_mixed_seq s;
            s = boot_rom_random_mixed_seq::type_id::create("tc27");
            s.num_txns = 1000;
            s.start(env.agent.sequencer);
        end

        #500;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_random_test

class boot_rom_crand_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_crand_test)

    function new(string name = "boot_rom_crand_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc28
            boot_rom_cr_pipeline_seq s;
            s = boot_rom_cr_pipeline_seq::type_id::create("tc28");
            s.num_reads = 200; s.start(env.agent.sequencer);
        end

        begin : tc29
            boot_rom_cr_oob_heavy_seq s;
            s = boot_rom_cr_oob_heavy_seq::type_id::create("tc29");
            s.num_reads = 200; s.start(env.agent.sequencer);
        end

        begin : tc30
            boot_rom_cr_write_order_seq s;
            s = boot_rom_cr_write_order_seq::type_id::create("tc30");
            s.num_each = 10; s.start(env.agent.sequencer);
        end

        begin : tc31
            boot_rom_cr_bready_delay_seq s;
            s = boot_rom_cr_bready_delay_seq::type_id::create("tc31");
            s.num_writes = 20; s.start(env.agent.sequencer);
        end

        #500;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_crand_test

class boot_rom_corner_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_corner_test)

    function new(string name = "boot_rom_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc34
            boot_rom_corner_reset_seq s;
            s = boot_rom_corner_reset_seq::type_id::create("tc34");
            s.is_write = 0; s.start(env.agent.sequencer);
        end

        begin : tc35
            boot_rom_corner_reset_seq s;
            s = boot_rom_corner_reset_seq::type_id::create("tc35");
            s.is_write = 1; s.start(env.agent.sequencer);
        end

        begin : tc39
            boot_rom_corner_rready_never_seq s;
            s = boot_rom_corner_rready_never_seq::type_id::create("tc39");
            s.start(env.agent.sequencer);
        end

        begin : tc40
            boot_rom_write_integrity_seq s;
            s = boot_rom_write_integrity_seq::type_id::create("tc40");
            s.start(env.agent.sequencer);
        end

        begin : tc41
            axi_rd_seq_item rd;
            rd = axi_rd_seq_item::type_id::create("tc41_oob_max");
            void'(rd.randomize());
            rd.araddr        = 32'hFFFF_FFFC;
            rd.rready_delay  = 0;
            begin
                uvm_sequence #(axi_seq_item_base) wrap_seq;

            end
        end

        #500;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_corner_test

class boot_rom_stress_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_stress_test)

    function new(string name = "boot_rom_stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        begin : tc53
            boot_rom_stress_read_seq s;
            s = boot_rom_stress_read_seq::type_id::create("tc53");
            s.num_reads = 10000; s.max_delay = 0; s.start(env.agent.sequencer);
        end

        begin : tc54
            boot_rom_stress_read_seq s;
            s = boot_rom_stress_read_seq::type_id::create("tc54");
            s.num_reads = 5000; s.max_delay = 5; s.start(env.agent.sequencer);
        end

        begin : tc55
            boot_rom_stress_write_seq s;
            s = boot_rom_stress_write_seq::type_id::create("tc55");
            s.num_writes = 1000; s.start(env.agent.sequencer);
        end

        begin : tc56
            boot_rom_random_mixed_seq s;
            s = boot_rom_random_mixed_seq::type_id::create("tc56");
            s.num_txns = 5000; s.start(env.agent.sequencer);
        end

        #500;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_stress_test

class boot_rom_full_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_full_test)

    function new(string name = "boot_rom_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        boot_rom_full_seq seq;
        phase.raise_objection(this);

        env.scoreboard.check_bresp_at_reset(2'b10);

        seq = boot_rom_full_seq::type_id::create("full_seq");
        seq.start(env.agent.sequencer);

        #3000;

        phase.drop_objection(this);
    endtask
endclass : boot_rom_full_test

class boot_rom_config_b_test extends boot_rom_full_test;
    `uvm_component_utils(boot_rom_config_b_test)

    function new(string name = "boot_rom_config_b_test", uvm_component parent = null);
        super.new(name, parent);
        ADDR_DECODE_CHECK = 1;
    endfunction
endclass : boot_rom_config_b_test

class boot_rom_config_c_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_config_c_test)

    function new(string name = "boot_rom_config_c_test", uvm_component parent = null);
        super.new(name, parent);
        ADDR_WIDTH        = 8;
        ADDR_DECODE_CHECK = 1;
    endfunction

    task run_phase(uvm_phase phase);
        boot_rom_full_seq seq;
        phase.raise_objection(this);
        seq = boot_rom_full_seq::type_id::create("cfg_c_seq");
        seq.start(env.agent.sequencer);
        #3000;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_config_c_test

class boot_rom_race_test extends boot_rom_base_test;
    `uvm_component_utils(boot_rom_race_test)

    function new(string name = "boot_rom_race_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        env.agent.driver.directed_race_test();
        #200;
        phase.drop_objection(this);
    endtask
endclass : boot_rom_race_test
