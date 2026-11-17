`ifndef HAZARD_MONITOR_SV
`define HAZARD_MONITOR_SV

// ============================================================
// FILE    : HazardUnit_monitor.sv
// BLOCK   : Hazard Unit
// PURPOSE : Passively samples all DUT inputs/outputs every clock
//           and broadcasts a hazard_seq_item on ap_port.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_monitor extends uvm_monitor;

    `uvm_component_utils(hazard_monitor)

    virtual hazard_if vif;
    uvm_analysis_port #(hazard_seq_item) ap_port;
    int unsigned trans_count;

    function new(string name = "hazard_monitor", uvm_component parent = null);
        super.new(name, parent);
        trans_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        if (!uvm_config_db #(virtual hazard_if)::get(this, "", "hazard_vif", vif))
            `uvm_fatal("HAZARD_MON", "Virtual interface hazard_vif not found in config_db")
    endfunction

    virtual task run_phase(uvm_phase phase);
        hazard_seq_item tx;
        // skip the first edge so DUT outputs are not X after init_signals()
        @(vif.mon_cb);
        forever begin
            tx = hazard_seq_item::type_id::create("tx");
            sample_signals(tx);
            tx.trans_id = trans_count++;
            ap_port.write(tx);
        end
    endtask

    virtual task sample_signals(hazard_seq_item tx);
        @(vif.mon_cb);

        // ---- Inputs ----
        tx.inst_19_15    = vif.mon_cb.inst_19_15;
        tx.inst_24_20    = vif.mon_cb.inst_24_20;
        tx.rd_ie         = vif.mon_cb.rd_ie;
        tx.stall_i       = vif.mon_cb.stall_i;
        tx.stall_d       = vif.mon_cb.stall_d;
        tx.reg_wr        = vif.mon_cb.reg_wr;
        tx.mem_r         = vif.mon_cb.mem_r;
        tx.buffer_empty  = vif.mon_cb.buffer_empty;
        tx.use_rs1       = vif.mon_cb.use_rs1;
        tx.use_rs2       = vif.mon_cb.use_rs2;
        tx.md_busy       = vif.mon_cb.md_busy;
        tx.md_req        = vif.mon_cb.md_req;
        tx.trap_flush    = vif.mon_cb.trap_flush;
        tx.pc_src        = vif.mon_cb.pc_src;
        tx.branch_taken  = vif.mon_cb.branch_taken;
        tx.csr_enable    = vif.mon_cb.csr_enable;
        tx.csr_imm_sel   = vif.mon_cb.csr_imm_sel;
        tx.csr_addr_id   = vif.mon_cb.csr_addr_id;     // NEW
        tx.csr_addr_ie   = vif.mon_cb.csr_addr_ie;     // NEW
        tx.csr_enable_ie = vif.mon_cb.csr_enable_ie;   // NEW

        // ---- DUT Outputs ----
        tx.dut_pc_freeze    = vif.mon_cb.pc_freeze;
        tx.dut_if_id_flush  = vif.mon_cb.if_id_flush;
        tx.dut_if_id_stall  = vif.mon_cb.if_id_stall;
        tx.dut_id_ie_flush  = vif.mon_cb.id_ie_flush;
        tx.dut_id_ie_stall  = vif.mon_cb.id_ie_stall;
        tx.dut_flush_buffer = vif.mon_cb.flush_buffer;
        tx.dut_fw_1         = vif.mon_cb.fw_1;
        tx.dut_fw_2         = vif.mon_cb.fw_2;
        tx.dut_flush_i      = vif.mon_cb.flush_i;

        `uvm_info("HAZARD_MON",
            $sformatf("Sampled trap=%0b pc_src=%0h -> flush=%0b stall=%0b fw1=%0b fw2=%0b",
                tx.trap_flush, tx.pc_src, tx.dut_if_id_flush, tx.dut_if_id_stall,
                tx.dut_fw_1, tx.dut_fw_2),
            UVM_HIGH)
    endtask

endclass : hazard_monitor

`endif // HAZARD_MONITOR_SV
