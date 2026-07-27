`ifndef DATABUS_AXI4LITE_SEQUENCER_SV
`define DATABUS_AXI4LITE_SEQUENCER_SV

class req_sequencer extends uvm_sequencer #(req_transaction);
    `uvm_component_utils(req_sequencer)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

class axi_sd_sequencer extends uvm_sequencer #(axi_sd_transaction);
    `uvm_component_utils(axi_sd_sequencer)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

// Coordinates request and AXI stimulus so timing-correlated scenarios
// (e.g. W channel completing before AW, simultaneous read+write) can
// be driven from a single virtual sequence.
class databus_vsequencer extends uvm_sequencer;

    req_sequencer    req_sqr;
    axi_sd_sequencer axi_sqr;

    `uvm_component_utils(databus_vsequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass

`endif
