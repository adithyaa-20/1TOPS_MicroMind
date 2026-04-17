`ifndef IDIEREGSITER_AGENT_SV
`define IDIEREGSITER_AGENT_SV

// ============================================================
// FILE    : IdIeRegister_agent.sv
// DUT     : IdIeRegister
// PURPOSE : Active UVM agent — groups sequencer, driver, and
//           monitor.  Driver and monitor both receive the
//           virtual interface via uvm_config_db.
//           connect_phase wires driver → sequencer.
//           Monitor's ap_port is connected in the environment.
// ============================================================

class IdIeRegister_agent extends uvm_agent;

    `uvm_component_utils(IdIeRegister_agent)

    // Sub-component handles
    IdIeRegister_sequencer sqr;
    IdIeRegister_driver    drv;
    IdIeRegister_monitor   mon;

    function new(string name = "IdIeRegister_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = IdIeRegister_sequencer::type_id::create("sqr", this);
        drv = IdIeRegister_driver   ::type_id::create("drv", this);
        mon = IdIeRegister_monitor  ::type_id::create("mon", this);
        `uvm_info("IDIE_AGT", "Agent: sqr + drv + mon created", UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE — driver seq_item_port → sequencer export
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
        `uvm_info("IDIE_AGT", "Agent: drv.seq_item_port → sqr connected",
            UVM_HIGH)
    endfunction

endclass : IdIeRegister_agent

`endif // IDIEREGSITER_AGENT_SV
