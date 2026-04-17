`ifndef PC_AGENT_SV
`define PC_AGENT_SV

// ============================================================
// FILE    : pc_agent.sv
// PROJECT : RISC-V RV32IM — PC Block UVM Testbench
// PURPOSE : PC Agent — container for sqr + drv + mon
//
// HIERARCHY INSIDE AGENT:
//   pc_agent
//     ├── pc_sequencer (sqr)
//     ├── pc_driver    (drv)
//     └── pc_monitor   (mon) ──► ap_port
//                                  │
//                          (connected in env)
//
// CONNECTIONS MADE HERE:
//   drv.seq_item_port ──► sqr.seq_item_export
//
// CONNECTIONS NOT MADE HERE:
//   mon.ap_port ──► sbd.ap_imp        (done in env)
//   mon.ap_port ──► cov.analysis_export (done in env)
// ============================================================

class pc_agent extends uvm_agent;

    // ── Sub-component handles ────────────────────────────────
    pc_sequencer sqr;   // manages transaction flow to driver
    pc_driver    drv;   // drives DUT inputs via drv_cb
    pc_monitor   mon;   // samples DUT outputs via mon_cb

    `uvm_component_utils(pc_agent)

    // ── Constructor ──────────────────────────────────────────
    function new(string name = "pc_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ── BUILD PHASE ──────────────────────────────────────────
    // Create sqr, drv, mon using factory
    // type_id::create allows factory overrides in tests
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        sqr = pc_sequencer::type_id::create("sqr", this);
        drv = pc_driver::type_id::create("drv",    this);
        mon = pc_monitor::type_id::create("mon",   this);

        `uvm_info("PC_AGT",
            $sformatf("Agent [%s] — sqr + drv + mon created",
            get_full_name()), UVM_HIGH)
    endfunction

    // ── CONNECT PHASE ────────────────────────────────────────
    // Wire driver TLM port to sequencer TLM export
    // Sequence sends tx → sequencer buffers it →
    // driver pulls it via get_next_item()
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        drv.seq_item_port.connect(sqr.seq_item_export);

        `uvm_info("PC_AGT",
            $sformatf("Agent [%s] — drv.seq_item_port connected to sqr.seq_item_export",
            get_full_name()), UVM_HIGH)
    endfunction

endclass

`endif // PC_AGENT_SV
