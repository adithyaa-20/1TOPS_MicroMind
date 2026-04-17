
`ifndef IFIDREGISTER_AGENT_SV
`define IFIDREGISTER_AGENT_SV

// ============================================================
// FILE    : IfIdRegister_agent.sv
// DUT     : IfIdRegister
// PURPOSE : Active UVM agent containing sequencer, driver,
//           and monitor.
//           connect_phase wires driver → sequencer.
//           Monitor ap_port connected in the environment.
// ============================================================

`include "uvm_macros.svh"   
import uvm_pkg::*;         



class IfIdRegister_agent extends uvm_agent;

    `uvm_component_utils(IfIdRegister_agent)

    IfIdRegister_sequencer sqr;
    IfIdRegister_driver    drv;
    IfIdRegister_monitor   mon;

    function new(string name = "IfIdRegister_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = IfIdRegister_sequencer::type_id::create("sqr", this);
        drv = IfIdRegister_driver   ::type_id::create("drv", this);
        mon = IfIdRegister_monitor  ::type_id::create("mon", this);
        `uvm_info("IFID_AGT","Agent: sqr + drv + mon created",UVM_HIGH)
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
        `uvm_info("IFID_AGT","Agent: drv → sqr connected",UVM_HIGH)
    endfunction

endclass : IfIdRegister_agent

`endif // IFIDREGISTER_AGENT_SV
