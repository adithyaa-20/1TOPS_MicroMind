`ifndef INSTRUCTIONDECODER_DRIVER_SV
`define INSTRUCTIONDECODER_DRIVER_SV

class InstructionDecoder_driver extends uvm_driver #(InstructionDecoder_seq_item);

    `uvm_component_utils(InstructionDecoder_driver)

    virtual InstructionDecoder_if vif;

    function new(string name = "InstructionDecoder_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual InstructionDecoder_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for driver")
    endfunction

    task run_phase(uvm_phase phase);
        InstructionDecoder_seq_item req;

        // Reset drive
        vif.inst_out <= '0;
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(req);

            // Apply stimulus. DUT is combinational, so drive on the
            // clock edge and let combinational logic settle before
            // the monitor samples on the same edge (assertion driven
            // sampling pattern established for this block).
            vif.inst_out <= req.inst_out;

            @(posedge vif.clk);
            #1; // allow combinational settle after the edge

            seq_item_port.item_done();
        end
    endtask

endclass

`endif
