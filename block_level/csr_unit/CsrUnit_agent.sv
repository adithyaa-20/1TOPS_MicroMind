// =============================================================================
// CsrUnit_agent.sv
// One UVM agent per logical interface (Section 2.2): all three are active
// (sequencer + driver). The monitor itself lives at env level since it is
// a single passive observer of the shared interface (Section 3.1).
// =============================================================================

class decode_agent extends uvm_agent;
    `uvm_component_utils(decode_agent)

    csr_decode_sequencer sequencer;
    decode_driver         driver;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = csr_decode_sequencer::type_id::create("sequencer", this);
        driver    = decode_driver::type_id::create("driver", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : decode_agent


class trap_agent extends uvm_agent;
    `uvm_component_utils(trap_agent)

    csr_trap_sequencer sequencer;
    trap_driver         driver;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = csr_trap_sequencer::type_id::create("sequencer", this);
        driver    = trap_driver::type_id::create("driver", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : trap_agent


class irq_agent extends uvm_agent;
    `uvm_component_utils(irq_agent)

    csr_irq_sequencer sequencer;
    irq_driver         driver;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = csr_irq_sequencer::type_id::create("sequencer", this);
        driver    = irq_driver::type_id::create("driver", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : irq_agent
