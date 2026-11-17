`ifndef HAZARD_DRIVER_SV
`define HAZARD_DRIVER_SV

// ============================================================
// FILE    : HazardUnit_driver.sv
// BLOCK   : Hazard Unit
// PURPOSE : Drives all DUT inputs (incl. md_req and CSR address
//           inputs) each time a sequence item is received.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_driver extends uvm_driver #(hazard_seq_item);

    `uvm_component_utils(hazard_driver)

    virtual hazard_if vif;

    function new(string name = "hazard_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual hazard_if)::get(this, "", "hazard_vif", vif))
            `uvm_fatal("HAZARD_DRV", "Virtual interface hazard_vif not found in config_db")
    endfunction

    virtual task run_phase(uvm_phase phase);
        hazard_seq_item tx;
        init_signals();
        forever begin
            seq_item_port.get_next_item(tx);
            drive_tx(tx);
            seq_item_port.item_done();
        end
    endtask

    virtual task init_signals();
        @(vif.drv_cb);
        vif.drv_cb.inst_19_15    <= 5'b0;
        vif.drv_cb.inst_24_20    <= 5'b0;
        vif.drv_cb.rd_ie         <= 5'b0;
        vif.drv_cb.stall_i       <= 1'b0;
        vif.drv_cb.stall_d       <= 1'b0;
        vif.drv_cb.reg_wr        <= 1'b0;
        vif.drv_cb.mem_r         <= 1'b0;
        vif.drv_cb.buffer_empty  <= 1'b0;
        vif.drv_cb.use_rs1       <= 1'b0;
        vif.drv_cb.use_rs2       <= 1'b0;
        vif.drv_cb.md_busy       <= 1'b0;
        vif.drv_cb.md_req        <= 1'b0;
        vif.drv_cb.trap_flush    <= 1'b0;
        vif.drv_cb.pc_src        <= `PC_NEXT_IN;
        vif.drv_cb.branch_taken  <= 1'b0;
        vif.drv_cb.csr_enable    <= 1'b0;
        vif.drv_cb.csr_imm_sel   <= 1'b0;
        vif.drv_cb.csr_addr_id   <= 12'h0;   // NEW
        vif.drv_cb.csr_addr_ie   <= 12'h0;   // NEW
        vif.drv_cb.csr_enable_ie <= 1'b0;    // NEW
    endtask

    // HazardUnit is purely combinational: apply inputs, wait for settle.
    virtual task drive_tx(hazard_seq_item tx);
        @(vif.drv_cb);
        vif.drv_cb.inst_19_15    <= tx.inst_19_15;
        vif.drv_cb.inst_24_20    <= tx.inst_24_20;
        vif.drv_cb.rd_ie         <= tx.rd_ie;
        vif.drv_cb.stall_i       <= tx.stall_i;
        vif.drv_cb.stall_d       <= tx.stall_d;
        vif.drv_cb.reg_wr        <= tx.reg_wr;
        vif.drv_cb.mem_r         <= tx.mem_r;
        vif.drv_cb.buffer_empty  <= tx.buffer_empty;
        vif.drv_cb.use_rs1       <= tx.use_rs1;
        vif.drv_cb.use_rs2       <= tx.use_rs2;
        vif.drv_cb.md_busy       <= tx.md_busy;
        vif.drv_cb.md_req        <= tx.md_req;
        vif.drv_cb.trap_flush    <= tx.trap_flush;
        vif.drv_cb.pc_src        <= tx.pc_src;
        vif.drv_cb.branch_taken  <= tx.branch_taken;
        vif.drv_cb.csr_enable    <= tx.csr_enable;
        vif.drv_cb.csr_imm_sel   <= tx.csr_imm_sel;
        vif.drv_cb.csr_addr_id   <= tx.csr_addr_id;     // NEW
        vif.drv_cb.csr_addr_ie   <= tx.csr_addr_ie;     // NEW
        vif.drv_cb.csr_enable_ie <= tx.csr_enable_ie;   // NEW

        @(vif.drv_cb);

        `uvm_info("HAZARD_DRV",
            $sformatf("Drove tx #%0d [%s] trap=%0b pc_src=%0h md_busy=%0b md_req=%0b csr_en=%0b csr_en_ie=%0b",
                tx.trans_id, tx.trans_type, tx.trap_flush, tx.pc_src, tx.md_busy, tx.md_req,
                tx.csr_enable, tx.csr_enable_ie),
            UVM_HIGH)
    endtask

endclass : hazard_driver

`endif // HAZARD_DRIVER_SV
