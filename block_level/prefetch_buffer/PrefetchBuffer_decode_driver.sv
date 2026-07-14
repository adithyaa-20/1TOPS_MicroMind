//------------------------------------------------------------------------
// PrefetchBuffer_decode_driver.sv
// Drives read_enable on posedge clk. Holds value stable for one cycle
// per transaction. Sends an analysis copy of every driven item.
//------------------------------------------------------------------------
class PrefetchBuffer_decode_driver extends uvm_driver #(PrefetchBuffer_decode_seq_item);

    `uvm_component_utils(PrefetchBuffer_decode_driver)

    virtual PrefetchBuffer_if vif;
    uvm_analysis_port #(PrefetchBuffer_decode_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual PrefetchBuffer_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for decode_driver")
    endfunction

    task run_phase(uvm_phase phase);
        vif.read_enable <= 1'b0;

        forever begin
            seq_item_port.get_next_item(req);
            @(posedge vif.clk);
            if (!vif.rst_n)
                vif.read_enable <= 1'b0;
            else
                vif.read_enable <= req.read_enable;
            ap.write(req);
            seq_item_port.item_done();
        end
    endtask

endclass : PrefetchBuffer_decode_driver
