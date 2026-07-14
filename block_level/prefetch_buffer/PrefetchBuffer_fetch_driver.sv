//------------------------------------------------------------------------
// PrefetchBuffer_fetch_driver.sv
// Drives fetch-side signals on posedge clk. Holds values stable for one
// cycle per transaction. Sends an analysis copy of every driven item.
//------------------------------------------------------------------------
class PrefetchBuffer_fetch_driver extends uvm_driver #(PrefetchBuffer_fetch_seq_item);

    `uvm_component_utils(PrefetchBuffer_fetch_driver)

    virtual PrefetchBuffer_if vif;
    uvm_analysis_port #(PrefetchBuffer_fetch_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual PrefetchBuffer_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for fetch_driver")
    endfunction

    task run_phase(uvm_phase phase);
        // Idle defaults until first item arrives / during reset
        vif.fetch_valid     <= 1'b0;
        vif.instr_fetch_out <= 32'h0;
        vif.PC_Current      <= 32'h0;

        forever begin
            seq_item_port.get_next_item(req);
            @(posedge vif.clk);
            if (!vif.rst_n) begin
                vif.fetch_valid     <= 1'b0;
                vif.instr_fetch_out <= 32'h0;
                vif.PC_Current      <= 32'h0;
            end else begin
                vif.fetch_valid     <= req.fetch_valid;
                vif.instr_fetch_out <= req.instr_fetch_out;
                vif.PC_Current      <= req.PC_Current;
            end
            ap.write(req);
            seq_item_port.item_done();
        end
    endtask

endclass : PrefetchBuffer_fetch_driver
