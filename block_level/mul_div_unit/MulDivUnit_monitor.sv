// ============================================================
// muldiv_monitor.sv — UVM Monitor for MulDivUnit
// ============================================================
`ifndef MULDIV_MONITOR_SV
`define MULDIV_MONITOR_SV

class muldiv_monitor extends uvm_monitor;

    `uvm_component_utils(muldiv_monitor)

    // Virtual interface
    virtual muldiv_if.MON_MP vif;

    // Analysis port — writes completed transactions to scoreboard and coverage
    uvm_analysis_port #(muldiv_seq_item) ap_port;

    function new(string name = "muldiv_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        if (!uvm_config_db #(virtual muldiv_if)::get(this, "", "muldiv_vif", vif))
            `uvm_fatal("NO_VIF", "muldiv_monitor: muldiv_vif not found in config_db")
    endfunction

    // --------------------------------------------------------
    // run_phase — sample every posedge
    // --------------------------------------------------------
    task run_phase(uvm_phase phase);
        muldiv_seq_item tx;
        logic prev_busy = 1'b0;
        logic [5:0]  cap_alu_ctrl;
        logic [31:0] cap_rd_1, cap_rd_2;
        int unsigned busy_cnt = 0;

        // Wait for reset to release
        @(vif.mon_cb iff vif.mon_cb.rst_n === 1'b0);
        @(vif.mon_cb);

        forever begin
            @(vif.mon_cb);

            // Detect operation issue: busy transitions 0->1 (or immediate single-cycle result)
            // Sample inputs on the SAME cycle mul_en/div_en goes true
            // We detect this as: alu_ctrl is valid M-ext code AND prev md_busy was 0
            // For special cases: md_busy never asserts; we detect completion differently

            // Track busy rising edge — capture operands
            if (vif.mon_cb.md_busy === 1'b1 && prev_busy === 1'b0) begin
                cap_alu_ctrl = vif.mon_cb.alu_ctrl;
                cap_rd_1     = vif.mon_cb.rd_1;
                cap_rd_2     = vif.mon_cb.rd_2;
                busy_cnt     = 0;
            end

            // While busy — increment counter
            if (vif.mon_cb.md_busy === 1'b1)
                busy_cnt++;

            // Detect busy falling edge — operation complete, send transaction
            if (vif.mon_cb.md_busy === 1'b0 && prev_busy === 1'b1) begin
                tx = muldiv_seq_item::type_id::create("mon_tx");
                tx.alu_ctrl        = cap_alu_ctrl;
                tx.rd_1            = cap_rd_1;
                tx.rd_2            = cap_rd_2;
                tx.dec_md_result   = vif.mon_cb.md_result;
                tx.dec_md_busy     = vif.mon_cb.md_busy;
                tx.busy_cycle_count = busy_cnt;

                `uvm_info("MON", $sformatf("Op complete: %s | result=0x%08X busy_cycles=%0d",
                    tx.convert2string(), tx.dec_md_result, tx.busy_cycle_count), UVM_HIGH)

                ap_port.write(tx);
                busy_cnt = 0;
            end

            // Detect special-case completion (no busy assert):
            // alu_ctrl valid M-ext + rd_2==0 (div-by-zero) or overflow, and md_busy stays 0
            // One cycle after alu_ctrl seen, if md_busy still 0, capture
            if (prev_busy === 1'b0 && vif.mon_cb.md_busy === 1'b0) begin
                logic [5:0] ac = vif.mon_cb.alu_ctrl;
                if (ac inside {`ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU}) begin
                    if (vif.mon_cb.rd_2 == 32'd0 ||
                       ((ac == `ALU_DIV || ac == `ALU_REM) &&
                         vif.mon_cb.rd_1 == 32'h80000000 &&
                         vif.mon_cb.rd_2 == 32'hFFFFFFFF))
                    begin
                        // Capture on the cycle AFTER stimulus is presented
                        // (result appears combinatorially in same cycle for special cases)
                        @(vif.mon_cb);
                        tx = muldiv_seq_item::type_id::create("mon_tx_sc");
                        tx.alu_ctrl         = ac;
                        tx.rd_1             = vif.mon_cb.rd_1;
                        tx.rd_2             = vif.mon_cb.rd_2;
                        tx.dec_md_result    = vif.mon_cb.md_result;
                        tx.dec_md_busy      = vif.mon_cb.md_busy;
                        tx.busy_cycle_count = 0;   // Special case: 0 busy cycles

                        `uvm_info("MON", $sformatf("Special-case op: %s", tx.convert2string()), UVM_MEDIUM)
                        ap_port.write(tx);
                    end
                end
            end

            prev_busy = vif.mon_cb.md_busy;
        end
    endtask

    // --------------------------------------------------------
    // Check No X/Z on outputs every cycle
    // --------------------------------------------------------
    task check_no_xz();
        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.rst_n === 1'b0) begin
                if ($isunknown(vif.mon_cb.md_busy))
                    `uvm_error("MON_XZ", "md_busy is X or Z after reset released")
                if ($isunknown(vif.mon_cb.md_result))
                    `uvm_error("MON_XZ", "md_result is X or Z after reset released")
            end
        end
    endtask

endclass : muldiv_monitor

`endif // MULDIV_MONITOR_SV
