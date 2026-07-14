//=============================================================================
// InstructionFetchUnit_agent.sv
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_AGENT_SV
`define INSTRUCTIONFETCHUNIT_AGENT_SV

class InstructionFetchUnit_agent extends uvm_agent;

  `uvm_component_utils(InstructionFetchUnit_agent)

  InstructionFetchUnit_sequencer sequencer;
  InstructionFetchUnit_driver    driver;
  InstructionFetchUnit_monitor   monitor;

  function new(string name = "InstructionFetchUnit_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    monitor = InstructionFetchUnit_monitor::type_id::create("monitor", this);
    if (get_is_active() == UVM_ACTIVE) begin
      sequencer = InstructionFetchUnit_sequencer::type_id::create("sequencer", this);
      driver    = InstructionFetchUnit_driver::type_id::create("driver", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE)
      driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction

endclass

`endif
