`ifndef INSTRUCTIONDECODER_AGENT_SV
`define INSTRUCTIONDECODER_AGENT_SV

class InstructionDecoder_agent extends uvm_agent;
    `uvm_component_utils(InstructionDecoder_agent)

    InstructionDecoder_sequencer sequencer;
    InstructionDecoder_driver    driver;
    InstructionDecoder_monitor   monitor;

    uvm_analysis_port #(InstructionDecoder_seq_item) ap;

    function new(string name = "InstructionDecoder_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap       = new("ap", this);
        monitor  = InstructionDecoder_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = InstructionDecoder_sequencer::type_id::create("sequencer", this);
            driver    = InstructionDecoder_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        monitor.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : InstructionDecoder_agent

`endif // INSTRUCTIONDECODER_AGENT_SV
