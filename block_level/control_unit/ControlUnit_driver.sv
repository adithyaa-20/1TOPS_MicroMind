`ifndef CU_DRIVER_SV
`define CU_DRIVER_SV

// ============================================================
// FILE    : cu_driver.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Drives op_code, fn_3, fn_7 onto the DUT interface
//           each clock cycle.
//
//  Overrides:
//    init_signals() — drive safe RTYPE/ADD defaults at T=0
//    drive_tx()     — apply item inputs on drv_cb, then wait
//                     one cycle for combinational outputs to
//                     settle before monitor samples
// ============================================================

class cu_driver extends riscv_base_driver #(cu_seq_item);

    `uvm_component_utils(cu_driver)

    // Virtual interface handle — set in build_phase
    virtual cu_if vif;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "cu_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — retrieve virtual interface from config_db
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual cu_if)::get(
                this, "", "cu_vif", vif))
            `uvm_fatal("CU_DRV",
                "Virtual interface cu_vif not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // INIT_SIGNALS — safe idle values before stimulus
    // Drive NOP (RTYPE/ADD) as the default quiescent state
    // ─────────────────────────────────────────────────────────
    virtual task init_signals();
        vif.drv_cb.op_code <= `OPCODE_RTYPE;
        vif.drv_cb.fn_3    <= `FUNCT3_0;
        vif.drv_cb.fn_7    <= `FUNCT7_NORMAL;
        @(vif.drv_cb);   // wait one cycle before starting
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_TX — apply inputs, wait one clock for outputs
    //
    // ControlUnit is purely combinational: outputs appear
    // within the same clock cycle after inputs are applied.
    // We drive at the drv_cb edge, then wait one more clock
    // so the monitor (on its mon_cb) can capture stable values.
    // ─────────────────────────────────────────────────────────
    virtual task drive_tx(cu_seq_item tx);
        @(vif.drv_cb);
        vif.drv_cb.op_code <= tx.cu_op_code;
        vif.drv_cb.fn_3    <= tx.cu_fn_3;
        vif.drv_cb.fn_7    <= tx.cu_fn_7;

        // Let combinational logic settle and monitor sample
        @(vif.drv_cb);

        `uvm_info("CU_DRV",
            $sformatf("Drove tx #%0d op_code=7'h%02h fn_3=%0h fn_7=7'h%02h",
                tx.trans_id, tx.cu_op_code, tx.cu_fn_3, tx.cu_fn_7),
            UVM_HIGH)
    endtask

endclass : cu_driver

`endif // CU_DRIVER_SV
