`ifndef MULDIVUNIT_MONITOR_SV
`define MULDIVUNIT_MONITOR_SV

class MulDivUnit_monitor extends uvm_monitor;
    `uvm_component_utils(MulDivUnit_monitor)

    virtual MulDivUnit_if vif;
    uvm_analysis_port #(MulDivUnit_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual MulDivUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("MONITOR", "No virtual interface found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        fork
            observe_resets();
            observe_operations();
        join
    endtask

    // ----------------------------------------------------------------
    // Thread 1: detect reset pulses and send to coverage
    // ----------------------------------------------------------------
    task observe_resets();
        MulDivUnit_seq_item rst_item;
        forever begin
            @(vif.monitor_cb);
            if (vif.monitor_cb.rst_n === 1'b0) begin
                rst_item = MulDivUnit_seq_item::type_id::create("rst_item");
                rst_item.rst_n            = 1'b0;
                rst_item.alu_ctrl         = vif.monitor_cb.alu_ctrl;
                rst_item.rd_1             = vif.monitor_cb.rd_1;
                rst_item.rd_2             = vif.monitor_cb.rd_2;
                rst_item.md_result        = vif.monitor_cb.md_result;
                rst_item.md_busy          = vif.monitor_cb.md_busy;
                rst_item.busy_cycle_count = 0;
                `uvm_info("MONITOR", "Reset pulse detected", UVM_HIGH)
                ap.write(rst_item);
                wait (vif.rst_n === 1'b1);
            end
        end
    endtask

    // ----------------------------------------------------------------
    // Thread 2: observe normal M-ext operations
    // ----------------------------------------------------------------
    task observe_operations();
        wait (vif.rst_n === 1'b1);
        @(vif.monitor_cb);
        forever begin
            observe_transaction();
        end
    endtask

    function automatic bit is_md_ctrl(logic [5:0] ctrl);
        return (ctrl == `ALU_MUL  || ctrl == `ALU_DIV  ||
                ctrl == `ALU_REM  || ctrl == `ALU_REMU  ||
                ctrl == `ALU_MULH || ctrl == `ALU_DIVU  ||
                ctrl == `ALU_MULSU|| ctrl == `ALU_MULU);
    endfunction

    task observe_transaction();
        MulDivUnit_seq_item item;
        int timeout;

        @(vif.monitor_cb);

        // Gate strictly on md_req (the DUT's "op accepted this cycle"
        // strobe = (mul_en||div_en) && !op_issued). See earlier notes:
        // !md_busy alone false-triggers on held special-case ops.
        if (!vif.monitor_cb.md_req ||
             vif.monitor_cb.rst_n === 1'b0)
            return;

        item = MulDivUnit_seq_item::type_id::create("mon_item");
        item.alu_ctrl         = vif.monitor_cb.alu_ctrl;
        item.rd_1             = vif.monitor_cb.rd_1;
        item.rd_2             = vif.monitor_cb.rd_2;
        item.rst_n            = vif.monitor_cb.rst_n;
        item.busy_cycle_count = 0;

        @(vif.monitor_cb);
        timeout = 0;
        while (vif.monitor_cb.md_busy === 1'b1) begin
            item.busy_cycle_count++;
            if (timeout++ > 64)
                `uvm_fatal("MONITOR", "md_busy timeout in monitor")
            @(vif.monitor_cb);
        end

        item.md_result = vif.monitor_cb.md_result;
        item.md_busy   = vif.monitor_cb.md_busy;

        // NEW: flag ops cut short by reset, including a reset landing in
        // the first/only busy cycle of a shortcut (busy count would be 0).
        if (vif.monitor_cb.rst_n === 1'b0)
            item.rst_aborted = 1'b1;

        `uvm_info("MONITOR", item.convert2string(), UVM_HIGH)
        ap.write(item);
    endtask

endclass

`endif
