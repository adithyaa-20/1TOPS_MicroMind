`ifndef RISCV_BASE_DRIVER_SV
`define RISCV_BASE_DRIVER_SV

// ============================================================
// FILE    : riscv_base_driver.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base driver — run_phase loop is shared by ALL blocks
//           Each block ONLY overrides drive_tx() task
//
// HOW TO USE:
//   class ext_driver extends riscv_base_driver #(ext_seq_item);
//       virtual mem_intf vif;
//       // build_phase: get vif from config_db
//       // drive_tx(): drive imm and imm_src on interface
//   endclass
// ============================================================

class riscv_base_driver #(
    type REQ = riscv_base_seq_item
) extends uvm_driver #(REQ);

    `uvm_component_param_utils(riscv_base_driver #(REQ))

    // Transaction counter — useful for debug
    int unsigned drv_count;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_driver",
                 uvm_component parent = null);
        super.new(name, parent);
        drv_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // Block-level driver MUST call super.build_phase()
    // and then get vif from config_db
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — identical for ALL 20 block drivers
    // forever loop: get item → drive it → signal done
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        // Initialize interface to safe state before driving
        init_signals();

        forever begin
            // BLOCKING — waits until sequence sends next item
            seq_item_port.get_next_item(req);

            // Stamp transaction with ID and time
            req.trans_id  = drv_count;
            req.timestamp = $time;

            `uvm_info("BASE_DRV",
                $sformatf("Driving tx #%0d [%s]",
                drv_count, req.trans_type), UVM_HIGH)

            // Drive signals on interface
            // This is the ONLY task that changes per block
            drive_tx(req);

            drv_count++;

            // Tell sequencer this item is done
            // Sequencer can now send the next item
            seq_item_port.item_done();
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // INIT_SIGNALS — drive safe idle state at start
    // Override per block to set correct idle values
    // ─────────────────────────────────────────────────────────
    virtual task init_signals();
        // Default: do nothing
        // Block driver overrides with correct idle signal values
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_TX — MUST be overridden by every block driver
    // Contains: clock synchronization + signal driving logic
    //
    // Example for ext_driver:
    //   task drive_tx(ext_seq_item tx);
    //       @(vif.drv_cb);
    //       vif.drv_cb.imm     <= tx.imm;
    //       vif.drv_cb.imm_src <= tx.imm_src;
    //       @(vif.drv_cb);
    //       tx.imm_ex = vif.drv_cb.imm_ex;
    //   endtask
    // ─────────────────────────────────────────────────────────
    virtual task drive_tx(REQ tx);
        `uvm_fatal("BASE_DRV",
            "drive_tx() MUST be overridden in block-level driver")
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — print driver statistics
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("BASE_DRV",
            $sformatf("Driver %s sent %0d transactions",
            get_full_name(), drv_count), UVM_LOW)
    endfunction

endclass

`endif // RISCV_BASE_DRIVER_SV
