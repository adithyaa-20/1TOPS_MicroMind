`ifndef RISCV_BASE_AGENT_SV
`define RISCV_BASE_AGENT_SV

// ============================================================
// FILE    : riscv_base_agent.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base agent — groups sequencer + driver + monitor
//           Structure is 100% identical for ALL 20 blocks
//           Only the component types change via parameters
//
// CONNECTIONS:
//   driver.seq_item_port ──► sequencer.seq_item_export
//   monitor.ap_port (connected in env to sbd and cov)
// ============================================================

class riscv_base_agent #(
    type REQ = riscv_base_seq_item,
    type SQR = riscv_base_sequencer #(riscv_base_seq_item),
    type DRV = riscv_base_driver     #(riscv_base_seq_item),
    type MON = riscv_base_monitor    #(riscv_base_seq_item)
) extends uvm_agent;

    // Sub-component handles
    SQR sqr;
    DRV drv;
    MON mon;

    `uvm_component_param_utils(riscv_base_agent #(REQ, SQR, DRV, MON))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create all 3 sub-components
    // type_id::create uses factory — ensures correct child
    // class types are instantiated when overridden
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        sqr = SQR::type_id::create("sqr", this);
        drv = DRV::type_id::create("drv", this);
        mon = MON::type_id::create("mon", this);

        `uvm_info("BASE_AGT",
            $sformatf("Agent %s: sqr+drv+mon created",
            get_full_name()), UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE — wire driver to sequencer
    // This TLM connection is identical for ALL 20 agents
    // Monitor ap_port is connected in env (not here)
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Driver pulls transactions from sequencer
        drv.seq_item_port.connect(sqr.seq_item_export);

        `uvm_info("BASE_AGT",
            $sformatf("Agent %s: drv→sqr connected",
            get_full_name()), UVM_HIGH)
    endfunction

endclass

`endif // RISCV_BASE_AGENT_SV
