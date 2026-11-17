// =============================================================================
// CsrUnit_monitor.sv
// csr_monitor -- passive, samples all DUT ports each posedge clk and
// broadcasts a unified csr_mon_txn to the scoreboard and coverage collector.
// RTL-sync change: also captures csr_imm_sel, zimm and instret_commit.
// =============================================================================

class csr_monitor extends uvm_monitor;
    `uvm_component_utils(csr_monitor)

    virtual CsrUnit_if vif;

    uvm_analysis_port #(csr_mon_txn) sb_ap;   // -> scoreboard
    uvm_analysis_port #(csr_mon_txn) cov_ap;  // -> coverage collector

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sb_ap  = new("sb_ap", this);
        cov_ap = new("cov_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual CsrUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "virtual interface not set for csr_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        csr_mon_txn txn;
        forever begin
            @(vif.mon_cb);
            txn = csr_mon_txn::type_id::create("txn");

            txn.rst_n           = vif.mon_cb.rst_n;
            txn.irq_software    = vif.mon_cb.irq_software;
            txn.irq_timer       = vif.mon_cb.irq_timer;
            txn.irq_external    = vif.mon_cb.irq_external;
            txn.csr_enable      = vif.mon_cb.csr_enable;
            txn.csr_addr        = vif.mon_cb.csr_addr;
            txn.funct3          = vif.mon_cb.funct3;
            txn.mret            = vif.mon_cb.mret;
            txn.csr_imm_sel     = vif.mon_cb.csr_imm_sel;
            txn.zimm            = vif.mon_cb.zimm;
            txn.instret_commit  = vif.mon_cb.instret_commit;
            txn.csr_wdata_in    = vif.mon_cb.csr_imm_sel ?
                                      {27'b0, vif.mon_cb.zimm} : vif.mon_cb.rd_1;
            txn.exception_taken = vif.mon_cb.exception_taken;
            txn.exception_code  = vif.mon_cb.exception_code;
            txn.interrupt_taken = vif.mon_cb.interrupt_taken;
            txn.interrupt_code  = vif.mon_cb.interrupt_code;
            txn.pc_location     = vif.mon_cb.pc_location;
            txn.mtval_data      = vif.mon_cb.mtval_data;

            txn.mie_bits        = vif.mon_cb.mie_bits;
            txn.global_mie      = vif.mon_cb.global_mie;
            txn.csr_rdata       = vif.mon_cb.csr_rdata;
            txn.mret_pc         = vif.mon_cb.mret_pc;
            txn.trap_pc         = vif.mon_cb.trap_pc;

            `uvm_info("MON", txn.sprint(), UVM_HIGH)

            sb_ap.write(txn);
            cov_ap.write(txn);
        end
    endtask

endclass : csr_monitor
