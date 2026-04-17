`ifndef RISCV_BASE_MONITOR_SV
`define RISCV_BASE_MONITOR_SV

// ============================================================
// FILE    : riscv_base_monitor.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base monitor — ap_port creation, forever loop,
//           and broadcast are shared by ALL 20 blocks
//           Each block ONLY overrides sample_signals() task
//
// FLOW:
//   Interface signals → sample_signals() → ap_port.write()
//                                              │
//                              ┌───────────────┴──────────────┐
//                          scoreboard                    coverage
// ============================================================

class riscv_base_monitor #(
    type REQ = riscv_base_seq_item
) extends uvm_monitor;

    // Analysis port — broadcasts to scoreboard AND coverage
    // One write() call reaches multiple subscribers
    uvm_analysis_port #(REQ) ap_port;

    // Counter for debug
    int unsigned mon_count;

    `uvm_component_param_utils(riscv_base_monitor #(REQ))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
        mon_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create ap_port ONCE here
    // All 20 monitors inherit this — no need to repeat
    // Block monitor also gets vif from config_db here
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Create analysis port — same for ALL blocks
        ap_port = new("ap_port", this);
        `uvm_info("BASE_MON",
            $sformatf("Monitor %s ap_port created",
            get_full_name()), UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — identical for ALL 20 block monitors
    // forever: wait for valid activity → sample → broadcast
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        REQ tx;
        forever begin
            // Create new transaction using factory
            // factory ensures correct child type is created
            tx = REQ::type_id::create("tx");

            // Sample interface signals into transaction
            // This is the ONLY task that changes per block
            sample_signals(tx);

            // Stamp timestamp
            tx.timestamp = $time;
            tx.trans_id  = mon_count;

            `uvm_info("BASE_MON",
                $sformatf("Sampled tx #%0d [%s]",
                mon_count, tx.trans_type), UVM_HIGH)

            // Broadcast to ALL connected subscribers
            // scoreboard and coverage both receive this
            ap_port.write(tx);

            mon_count++;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_SIGNALS — MUST be overridden by every block monitor
    // Contains: clock sync + signal sampling from vif
    //
    // Example for ext_monitor:
    //   task sample_signals(ext_seq_item tx);
    //       @(vif.mon_cb);
    //       tx.imm     = vif.mon_cb.imm;
    //       tx.imm_src = vif.mon_cb.imm_src;
    //       tx.imm_ex  = vif.mon_cb.imm_ex;
    //       tx.actual  = vif.mon_cb.imm_ex;
    //       tx.trans_type = "EXTEND";
    //   endtask
    // ─────────────────────────────────────────────────────────
    virtual task sample_signals(REQ tx);
        `uvm_fatal("BASE_MON",
            "sample_signals() MUST be overridden in block monitor")
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("BASE_MON",
            $sformatf("Monitor %s sampled %0d transactions",
            get_full_name(), mon_count), UVM_LOW)
    endfunction

endclass

`endif // RISCV_BASE_MONITOR_SV
