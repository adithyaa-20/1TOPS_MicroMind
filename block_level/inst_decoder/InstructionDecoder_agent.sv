`ifndef INSTRUCTIONDECODER_AGENT_SV
`define INSTRUCTIONDECODER_AGENT_SV

class InstructionDecoder_agent extends uvm_agent;

    `uvm_component_utils(InstructionDecoder_agent)

    InstructionDecoder_driver    driver;
    InstructionDecoder_sequencer sequencer;
    InstructionDecoder_monitor   monitor;

    function new(string name = "InstructionDecoder_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        driver    = InstructionDecoder_driver::type_id::create("driver", this);
        sequencer = InstructionDecoder_sequencer::type_id::create("sequencer", this);
        monitor   = InstructionDecoder_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass

`endif
