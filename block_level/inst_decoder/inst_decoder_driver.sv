`ifndef INST_DECODER_DRIVER_SV
`define INST_DECODER_DRIVER_SV
 
// ============================================================
// FILE    : inst_decoder_driver.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level driver for inst_decoder
//           Extends riscv_base_driver — inherits run_phase
//           forever loop and drv_count tracking.
//
//   Overrides:
//     init_signals() — safe idle state at startup
//     drive_tx()     — drives inst_out + stall_id each cycle
//
//   DUT is purely combinational — one clock cycle per txn:
//     cycle N   : apply inst_out + stall_id
//     cycle N+1 : outputs stable — monitor samples here
// ============================================================
 
class inst_decoder_driver extends riscv_base_driver #(inst_decoder_seq_item);
 
    `uvm_component_utils(inst_decoder_driver)
 
    virtual inst_decoder_if vif;
 
    function new(string name = "inst_decoder_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual inst_decoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("DEC_DRV",
                "inst_decoder_driver: vif not found in config_db")
    endfunction
 
    // ── Safe idle state ───────────────────────────────────────
    virtual task init_signals();
        vif.drv_cb.inst_out <= 32'h00000013;  // NOP = ADDI x0,x0,0
        vif.drv_cb.stall_id <= 1'b1;          // stall active at start
        @(vif.drv_cb);
        `uvm_info("DEC_DRV", "Interface initialised to idle (stall=1)", UVM_HIGH)
    endtask
 
    // ── Drive one transaction ─────────────────────────────────
    virtual task drive_tx(inst_decoder_seq_item tx);
        @(vif.drv_cb);
        vif.drv_cb.inst_out <= tx.instr;      // base class instr = DUT inst_out
        vif.drv_cb.stall_id <= tx.stall_id;
        // One extra cycle for combinational settle before monitor samples
        @(vif.drv_cb);
        `uvm_info("DEC_DRV",
            $sformatf("Drove tx#%0d inst=0x%08h stall=%0b",
                      tx.trans_id, tx.instr, tx.stall_id),
            UVM_HIGH)
    endtask
 
endclass : inst_decoder_driver
 
`endif // INST_DECODER_DRIVER_SV
