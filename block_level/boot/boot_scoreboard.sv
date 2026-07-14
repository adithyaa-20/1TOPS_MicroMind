class boot_rom_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(boot_rom_scoreboard)

    uvm_analysis_imp #(axi_seq_item_base, boot_rom_scoreboard) analysis_export;

    int ADDR_WIDTH        = 10;
    int ADDR_DECODE_CHECK = 0;

    localparam int DATA_WIDTH = 32;
    int MEM_DEPTH;
    logic [31:0] ref_mem[];

    localparam logic [1:0] OKAY   = 2'b00;
    localparam logic [1:0] SLVERR = 2'b10;

    int unsigned reads_checked  = 0;
    int unsigned writes_checked = 0;
    int unsigned passes         = 0;
    int unsigned errors         = 0;

    function new(string name = "boot_rom_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
        void'(uvm_config_db #(int)::get(this, "", "ADDR_WIDTH",        ADDR_WIDTH));
        void'(uvm_config_db #(int)::get(this, "", "ADDR_DECODE_CHECK", ADDR_DECODE_CHECK));
        MEM_DEPTH = (1 << ADDR_WIDTH);
        ref_mem   = new[MEM_DEPTH];
    endfunction

    function void start_of_simulation_phase(uvm_phase phase);
        string rom_file;
        foreach (ref_mem[i]) ref_mem[i] = 32'h0;
        if (!uvm_config_db #(string)::get(this, "", "rom_init_file", rom_file))
            rom_file = "bootloader.hex";
        $readmemh(rom_file, ref_mem, 0, MEM_DEPTH-1);
        `uvm_info("SB", $sformatf("Reference ROM loaded: %s (%0d words)", rom_file, MEM_DEPTH), UVM_LOW)
    endfunction

    function void write(axi_seq_item_base item);
        if (item.txn_type == axi_seq_item_base::READ) begin
            axi_rd_seq_item rd;
            if ($cast(rd, item)) check_read(rd);
        end else begin
            axi_wr_seq_item wr;
            if ($cast(wr, item)) check_write(wr);
        end
    endfunction

    function void check_read(axi_rd_seq_item item);
        logic [31:0] exp_data;
        logic [1:0]  exp_rresp;
        bit is_oob;
        int word_idx;
        reads_checked++;

        is_oob   = (|item.araddr[31: 12]);
        word_idx = item.araddr[2 +: 10];

        exp_data  = ref_mem[word_idx];
        exp_rresp = (ADDR_DECODE_CHECK && is_oob) ? SLVERR : OKAY;

        if (item.rresp !== exp_rresp) begin
            `uvm_error("SB_RRESP",
                $sformatf("RRESP mismatch: addr=0x%08h got=%02b exp=%02b",
                          item.araddr, item.rresp, exp_rresp))
            errors++;
        end else begin
            passes++;
        end

        if (item.rresp === OKAY) begin
            if (item.rdata !== exp_data) begin
                `uvm_error("SB_RDATA",
                    $sformatf("RDATA mismatch: addr=0x%08h got=0x%08h exp=0x%08h",
                              item.araddr, item.rdata, exp_data))
                errors++;
            end else begin
                `uvm_info("SB",
                    $sformatf("READ PASS: addr=0x%08h data=0x%08h",
                              item.araddr, item.rdata), UVM_HIGH)
                passes++;
            end
        end
    endfunction

    function void check_write(axi_wr_seq_item item);
        writes_checked++;
        if (item.bresp !== SLVERR) begin
            `uvm_error("SB_BRESP",
                $sformatf("BRESP mismatch: addr=0x%08h got=%02b exp=10 (SLVERR)",
                          item.awaddr, item.bresp))
            errors++;
        end else begin
            `uvm_info("SB",
                $sformatf("WRITE PASS: addr=0x%08h bresp=SLVERR", item.awaddr), UVM_HIGH)
            passes++;
        end
    endfunction

    function void check_bresp_at_reset(logic [1:0] bresp_val);
        if (bresp_val !== SLVERR) begin
            `uvm_error("SB_A14",
                $sformatf("BRESP not SLVERR at reset: got=%02b", bresp_val))
            errors++;
        end else begin
            `uvm_info("SB_A14", "BRESP=SLVERR at reset (PASS)", UVM_LOW)
            passes++;
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", "============================================", UVM_NONE)
        `uvm_info("SB", "         SCOREBOARD FINAL REPORT            ", UVM_NONE)
        `uvm_info("SB", "============================================", UVM_NONE)
        `uvm_info("SB", $sformatf("  ADDR_DECODE_CHECK = %0d", ADDR_DECODE_CHECK), UVM_NONE)
        `uvm_info("SB", $sformatf("  Reads  checked : %0d", reads_checked),  UVM_NONE)
        `uvm_info("SB", $sformatf("  Writes checked : %0d", writes_checked), UVM_NONE)
        `uvm_info("SB", $sformatf("  PASSED         : %0d", passes),         UVM_NONE)
        `uvm_info("SB", $sformatf("  ERRORS         : %0d", errors),         UVM_NONE)
        `uvm_info("SB", "============================================", UVM_NONE)
        if (errors == 0)
            `uvm_info("SB",  "  *** ALL CHECKS PASSED ***", UVM_NONE)
        else
            `uvm_error("SB", $sformatf("  *** %0d ERROR(S) FOUND ***", errors))
        `uvm_info("SB", "============================================", UVM_NONE)
    endfunction

endclass : boot_rom_scoreboard
