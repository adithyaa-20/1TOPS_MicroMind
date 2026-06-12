`ifndef IDIEREGSITER_MONITOR_SV
`define IDIEREGSITER_MONITOR_SV

// ============================================================
// FILE    : IdIeRegister_monitor.sv
// DUT     : IdIeRegister
// PURPOSE : Samples all 17 DUT inputs and 14 outputs every
//           rising clock edge and broadcasts transactions via
//           ap_port to the scoreboard and coverage collector.
//           A second parallel process monitors negedge rst_n
//           asynchronously for assertion A-01.
// ============================================================

class IdIeRegister_monitor extends uvm_monitor;

    `uvm_component_utils(IdIeRegister_monitor)

    // Analysis port — broadcasts to scoreboard AND coverage
    uvm_analysis_port #(IdIeRegister_seq_item) ap_port;

    // Virtual interface handle
    virtual IdIeRegister_if vif;

    // Sample counter
    int unsigned mon_count;
    bit          async_reset_pending;

    // ─────────────────────────────────────────────────────────
    function new(string name = "IdIeRegister_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
        mon_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        if (!uvm_config_db #(virtual IdIeRegister_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("IDIE_MON",
                "Virtual interface 'vif' not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — two parallel processes
    //   Process 1 : synchronous sampling on posedge clk
    //   Process 2 : asynchronous rst_n negedge sampling
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        fork
            sync_sample_loop();
            async_reset_loop();
        join
    endtask

    // ─────────────────────────────────────────────────────────
    // SYNC_SAMPLE_LOOP — posedge sampling
    // ─────────────────────────────────────────────────────────
    task sync_sample_loop();
        IdIeRegister_seq_item tx;
        forever begin
            @(vif.mon_cb);        
	    if (async_reset_pending) begin
                async_reset_pending = 0;
                continue;
            end   // wait for posedge + 1ns skew
            tx = IdIeRegister_seq_item::type_id::create("tx");
            sample_inputs(tx);
            sample_outputs(tx);
            tx.op_mode    = tx.get_mode();
            tx.trans_id   = mon_count;
            tx.timestamp  = $time;
            `uvm_info("IDIE_MON",
                $sformatf("Sampled tx#%0d mode=%s @%0t",
                mon_count, tx.op_mode.name(), $time), UVM_HIGH)
            ap_port.write(tx);
            mon_count++;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // ASYNC_RESET_LOOP — negedge rst_n sampling (A-01)
    //   Broadcasts a MODE_RESET transaction immediately after
    //   negedge rst_n so the scoreboard can verify async clear.
    // ─────────────────────────────────────────────────────────
    task async_reset_loop();
        IdIeRegister_seq_item tx;
        forever begin
            @(negedge vif.rst_n);
            #1;                      // 1 ns propagation window
            tx = IdIeRegister_seq_item::type_id::create("async_tx");
            tx.rst_n_val  = 1'b0;
            tx.id_ie_flush = vif.id_ie_flush;
            tx.op_mode    = MODE_RESET;
            tx.trans_id   = mon_count;
            tx.timestamp  = $time;
            sample_inputs(tx);
            sample_outputs(tx);
            `uvm_info("IDIE_MON",
                $sformatf("Async rst sampled @%0t — checking all outputs=0",
                $time), UVM_MEDIUM)
            ap_port.write(tx);
            mon_count++;
	    async_reset_pending=1;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_INPUTS — read all 16 input signals from mon_cb
    // ─────────────────────────────────────────────────────────
    task sample_inputs(IdIeRegister_seq_item tx);
        tx.op_code_id    = vif.mon_cb.op_code_id;
        tx.fn_3_id       = vif.mon_cb.fn_3_id;
        tx.result_src_id = vif.mon_cb.result_src_id;
        tx.mem_wr_id     = vif.mon_cb.mem_wr_id;
        tx.mem_r_id      = vif.mon_cb.mem_r_id;
        tx.alu_ctrl_id   = vif.mon_cb.alu_ctrl_id;
        tx.alu_src_id    = vif.mon_cb.alu_src_id;
        tx.reg_wr_id     = vif.mon_cb.reg_wr_id;
        tx.rd_1_id       = vif.mon_cb.rd_1_id;
        tx.rd_2_id       = vif.mon_cb.rd_2_id;
        tx.rd_id         = vif.mon_cb.rd_id;
        tx.pc_out_id     = vif.mon_cb.pc_out_id;
        tx.imm_ex_id     = vif.mon_cb.imm_ex_id;
        tx.pc_next_id    = vif.mon_cb.pc_next_id;
        tx.id_ie_flush   = vif.mon_cb.id_ie_flush;
        tx.rst_n_val     = vif.rst_n;
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_OUTPUTS — read all 14 output signals directly
    //   (outputs are registered; read directly from interface,
    //    not via clocking block, for async reset path too)
    // ─────────────────────────────────────────────────────────
    task sample_outputs(IdIeRegister_seq_item tx);
        tx.op_code_ie    = vif.op_code_ie;
        tx.fn_3_ie       = vif.fn_3_ie;
        tx.result_src_ie = vif.result_src_ie;
        tx.mem_wr_ie     = vif.mem_wr_ie;
        tx.mem_r_ie      = vif.mem_r_ie;
        tx.alu_ctrl_ie   = vif.alu_ctrl_ie;
        tx.alu_src_ie    = vif.alu_src_ie;
        tx.reg_wr_ie     = vif.reg_wr_ie;
        tx.rd_1_ie       = vif.rd_1_ie;
        tx.rd_2_ie       = vif.rd_2_ie;
        tx.rd_ie         = vif.rd_ie;
        tx.pc_out_ie     = vif.pc_out_ie;
        tx.imm_ex_ie     = vif.imm_ex_ie;
        tx.pc_next_ie    = vif.pc_next_ie;
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IDIE_MON",
            $sformatf("Monitor sampled %0d transactions", mon_count),
            UVM_LOW)
    endfunction

endclass : IdIeRegister_monitor

`endif // IDIEREGSITER_MONITOR_SV
