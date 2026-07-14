//------------------------------------------------------------------------
// PrefetchBuffer_monitor.sv
// Passive output monitor. Samples {rst_n, flush_buffer, fetch_valid,
// instr_fetch_out, PC_Current, read_enable, Buffer_full, Buffer_Empty_in,
// inst_out_in, PC_out_in} plus whitebox {wr_ptr, rd_ptr, count} on
// negedge clk, and broadcasts one full-state transaction per cycle to
// the scoreboard and coverage collector.
//------------------------------------------------------------------------
class PrefetchBuffer_txn extends uvm_object;

    bit        rst_n;
    bit        flush_buffer;
    bit        fetch_valid;
    bit [31:0] instr_fetch_out;
    bit [31:0] PC_Current;
    bit        read_enable;

    bit        Buffer_full;
    bit        Buffer_Empty_in;
    bit [31:0] inst_out_in;
    bit [31:0] PC_out_in;

    bit [1:0]  wr_ptr;
    bit [1:0]  rd_ptr;
    bit [2:0]  count;

    `uvm_object_utils(PrefetchBuffer_txn)

    function new(string name = "PrefetchBuffer_txn");
        super.new(name);
    endfunction

endclass : PrefetchBuffer_txn


class PrefetchBuffer_monitor extends uvm_monitor;

    `uvm_component_utils(PrefetchBuffer_monitor)

    virtual PrefetchBuffer_if vif;
    uvm_analysis_port #(PrefetchBuffer_txn) sb_ap;
    uvm_analysis_port #(PrefetchBuffer_txn) cov_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sb_ap  = new("sb_ap", this);
        cov_ap = new("cov_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual PrefetchBuffer_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for monitor")
    endfunction

    task run_phase(uvm_phase phase);
        PrefetchBuffer_txn txn;
        forever begin
            @(negedge vif.clk);
            txn = PrefetchBuffer_txn::type_id::create("txn");
            txn.rst_n           = vif.rst_n;
            txn.flush_buffer    = vif.flush_buffer;
            txn.fetch_valid     = vif.fetch_valid;
            txn.instr_fetch_out = vif.instr_fetch_out;
            txn.PC_Current      = vif.PC_Current;
            txn.read_enable     = vif.read_enable;

            txn.Buffer_full      = vif.Buffer_full;
            txn.Buffer_Empty_in  = vif.Buffer_Empty_in;
            txn.inst_out_in      = vif.inst_out_in;
            txn.PC_out_in        = vif.PC_out_in;

            txn.wr_ptr = vif.wb_wr_ptr;
            txn.rd_ptr = vif.wb_rd_ptr;
            txn.count  = vif.wb_count;

            sb_ap.write(txn);
            cov_ap.write(txn);
        end
    endtask

endclass : PrefetchBuffer_monitor
