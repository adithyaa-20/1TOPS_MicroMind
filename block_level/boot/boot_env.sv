class boot_rom_coverage extends uvm_subscriber #(axi_seq_item_base);

    `uvm_component_utils(boot_rom_coverage)

    int ADDR_WIDTH        = 10;
    int ADDR_DECODE_CHECK = 0;

    int MEM_DEPTH;
    bit rom_word_touched[];

    logic [31:0] obs_addr;
    logic [1:0]  obs_rresp;
    logic [1:0]  obs_bresp;
    int unsigned obs_rready_delay;
    int unsigned obs_bready_delay;
    int unsigned obs_pipeline_depth;
    bit          obs_is_oob;
    bit          obs_is_write;
    bit          obs_aw_first;
    bit          obs_concurrent_rw;
    int unsigned obs_write_order;

    covergroup cg_addr_region;
        cp_addr_region: coverpoint obs_addr[31:12] {
            bins in_window   = {20'h0};
            bins oob_low     = {[20'h1   : 20'hFF]};
            bins oob_high    = {[20'h100 : 20'hFFF]};
            bins oob_full    = {[20'h1000: 20'hFFFFF]};
        }
        cp_decode_check: coverpoint ADDR_DECODE_CHECK {
            bins lenient = {0};
            bins strict  = {1};
        }
        cx_addr_x_decode: cross cp_addr_region, cp_decode_check;
    endgroup

    covergroup cg_pipeline;
        cp_pipeline_depth: coverpoint obs_pipeline_depth {
            ignore_bins slots_0 = {0};
            bins slots_1 = {1};
            bins slots_2 = {2};
        }
        cp_rready_delay: coverpoint obs_rready_delay {
            bins immediate  = {0};
            bins short_del  = {[1:3]};
            bins medium_del = {[4:10]};
            bins long_del   = {[11:$]};
        }
        cx_pipe_x_delay: cross cp_pipeline_depth, cp_rready_delay {
            ignore_bins cold_start_overhead = binsof(cp_pipeline_depth) intersect {1} &&
                                               binsof(cp_rready_delay) intersect {0};

        }
    endgroup

    covergroup cg_rresp;
        cp_rresp: coverpoint obs_rresp {
            bins okay   = {2'b00};
            bins slverr = {2'b10};
        }
        cp_oob: coverpoint obs_is_oob {
            bins in_range = {1'b0};
            bins oob      = {1'b1};
        }
        cx_rresp_x_oob: cross cp_rresp, cp_oob {
            ignore_bins impossible = binsof(cp_rresp) intersect {2'b10} &&
                                      binsof(cp_oob) intersect {1'b0};

        }
    endgroup

    covergroup cg_rready_delay;
        cp_rready_d: coverpoint obs_rready_delay {
            bins immediate = {0};
            bins short_d   = {[1:3]};
            bins medium_d  = {[4:10]};
            bins long_d    = {[11:$]};
        }
    endgroup

    covergroup cg_write_order;
        cp_write_order: coverpoint obs_write_order {
            bins aw_first     = {0};
            bins w_first      = {1};
            bins simultaneous = {2};
        }
    endgroup

    covergroup cg_bready_delay;
        cp_bready_d: coverpoint obs_bready_delay {
            bins immediate = {0};
            bins short_d   = {[1:5]};
            bins medium_d  = {[6:20]};
            bins long_d    = {[21:$]};
        }
    endgroup

    covergroup cg_concurrent_rw;
        cp_concurrent: coverpoint obs_concurrent_rw {
            bins read_write_concurrent = {1'b1};
            bins sequential            = {1'b0};
        }
        cp_txn_type: coverpoint obs_is_write {
            bins read  = {1'b0};
            bins write = {1'b1};
        }
    endgroup

    function new(string name = "boot_rom_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_addr_region  = new();
        cg_pipeline     = new();
        cg_rresp        = new();
        cg_rready_delay = new();
        cg_write_order  = new();
        cg_bready_delay = new();
        cg_concurrent_rw = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db #(int)::get(this, "", "ADDR_WIDTH",        ADDR_WIDTH));
        void'(uvm_config_db #(int)::get(this, "", "ADDR_DECODE_CHECK", ADDR_DECODE_CHECK));
        MEM_DEPTH       = (1 << ADDR_WIDTH);
        rom_word_touched = new[MEM_DEPTH];
        foreach (rom_word_touched[i]) rom_word_touched[i] = 0;
    endfunction

    function void write(axi_seq_item_base item);
        if (item.txn_type == axi_seq_item_base::READ) begin
            axi_rd_seq_item rd;
            if (!$cast(rd, item)) return;

            obs_addr           = rd.araddr;
            obs_rresp          = rd.rresp;
            obs_rready_delay   = rd.rready_delay;
            obs_is_oob         = |(rd.araddr >> (ADDR_WIDTH + 2));
            obs_is_write       = 0;
            obs_pipeline_depth = rd.pipeline_depth;
            obs_concurrent_rw  = rd.concurrent_rw;

            begin
                int idx = (rd.araddr >> 2) & ((32'h1 << ADDR_WIDTH) - 1);
                if (idx < MEM_DEPTH) rom_word_touched[idx] = 1;
            end

            cg_addr_region.sample();
            cg_rresp.sample();
            cg_rready_delay.sample();
            cg_pipeline.sample();
            cg_concurrent_rw.sample();

        end else begin
            axi_wr_seq_item wr;
            if (!$cast(wr, item)) return;

            obs_addr          = wr.awaddr;
            obs_bresp         = wr.bresp;
            obs_bready_delay  = wr.bready_delay;
            obs_write_order   = (wr.aw_first === 1'bx) ? 2 : (wr.aw_first ? 0 : 1);
            obs_is_write      = 1;
            obs_concurrent_rw = wr.concurrent_rw;

            cg_write_order.sample();
            cg_bready_delay.sample();
            cg_concurrent_rw.sample();
        end
    endfunction

    function void report_phase(uvm_phase phase);
        int touched = 0;
        foreach (rom_word_touched[i])
            if (rom_word_touched[i]) touched++;

        `uvm_info("COV", "==========================================", UVM_NONE)
        `uvm_info("COV", "       FUNCTIONAL COVERAGE REPORT         ", UVM_NONE)
        `uvm_info("COV", "==========================================", UVM_NONE)
        `uvm_info("COV", $sformatf("  ROM word coverage: %0d / %0d (%.1f%%)",
                                    touched, MEM_DEPTH,
                                    100.0 * touched / MEM_DEPTH), UVM_NONE)
        `uvm_info("COV", $sformatf("  CG1 addr_region  : %.1f%%", cg_addr_region.get_coverage()),  UVM_NONE)
        `uvm_info("COV", $sformatf("  CG2 pipeline     : %.1f%%", cg_pipeline.get_coverage()),     UVM_NONE)
        `uvm_info("COV", $sformatf("  CG3 rresp        : %.1f%%", cg_rresp.get_coverage()),        UVM_NONE)
        `uvm_info("COV", $sformatf("  CG4 rready_delay : %.1f%%", cg_rready_delay.get_coverage()), UVM_NONE)
        `uvm_info("COV", $sformatf("  CG5 write_order  : %.1f%%", cg_write_order.get_coverage()),  UVM_NONE)
        `uvm_info("COV", $sformatf("  CG6 bready_delay : %.1f%%", cg_bready_delay.get_coverage()), UVM_NONE)
        `uvm_info("COV", $sformatf("  CG7 concurrent_rw: %.1f%%", cg_concurrent_rw.get_coverage()),UVM_NONE)
        `uvm_info("COV", "==========================================", UVM_NONE)

        if (touched < MEM_DEPTH)
            `uvm_warning("COV",
                $sformatf("ROM word coverage INCOMPLETE: %0d words never read", MEM_DEPTH - touched))
    endfunction

endclass : boot_rom_coverage

class boot_rom_env extends uvm_env;

    `uvm_component_utils(boot_rom_env)

    boot_rom_agent       agent;
    boot_rom_scoreboard  scoreboard;
    boot_rom_coverage    coverage;

    function new(string name = "boot_rom_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agent      = boot_rom_agent::type_id::create("agent",      this);
        scoreboard = boot_rom_scoreboard::type_id::create("scoreboard", this);
        coverage   = boot_rom_coverage::type_id::create("coverage", this);

        uvm_config_db #(uvm_active_passive_enum)::set(
            this, "agent", "is_active", UVM_ACTIVE);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(scoreboard.analysis_export);
        agent.ap.connect(coverage.analysis_export);
    endfunction

endclass : boot_rom_env
