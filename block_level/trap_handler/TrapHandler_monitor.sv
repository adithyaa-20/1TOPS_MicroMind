// ============================================================
// TrapHandler_monitor.sv — UVM Monitor
// ============================================================

class TrapHandler_monitor extends uvm_monitor;

    `uvm_component_utils(TrapHandler_monitor)

    virtual TrapHandler_if vif;

    uvm_analysis_port #(TrapHandler_seq_item) ap;

    function new(string name = "TrapHandler_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual TrapHandler_if)::get(this, "", "vif", vif))
            `uvm_fatal("MONITOR", "Could not get virtual interface from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        TrapHandler_seq_item item;
        @(posedge vif.clk); // skip time-zero unknowns

        forever begin
            @(vif.monitor_cb);
            item = TrapHandler_seq_item::type_id::create("item");

            // Capture inputs
            item.illegal_inst                 = vif.monitor_cb.illegal_inst;
            item.misalign_load                = vif.monitor_cb.misalign_load;
            item.misalign_store               = vif.monitor_cb.misalign_store;
            item.load_fault                   = vif.monitor_cb.load_fault;
            item.store_fault                  = vif.monitor_cb.store_fault;
            item.instruction_access_fault     = vif.monitor_cb.instruction_access_fault;
            item.if_id_pc_out                 = vif.monitor_cb.if_id_pc_out;
            item.id_ex_pc_out                 = vif.monitor_cb.id_ex_pc_out;
            item.current_pc                   = vif.monitor_cb.current_pc;
            item.jalr_pc                      = vif.monitor_cb.jalr_pc;
            item.ecall                        = vif.monitor_cb.ecall;
            item.ebreak                       = vif.monitor_cb.ebreak;
            item.irq_external                 = vif.monitor_cb.irq_external;
            item.irq_timer                    = vif.monitor_cb.irq_timer;
            item.irq_software                 = vif.monitor_cb.irq_software;
            item.inst_out                     = vif.monitor_cb.inst_out;
            item.global_mie                   = vif.monitor_cb.global_mie;
            item.bad_address                  = vif.monitor_cb.bad_address;
            item.instruction_address_misalign = vif.monitor_cb.instruction_address_misalign;
            item.mie_bits                     = vif.monitor_cb.mie_bits;

            // Capture outputs
            item.trap_flush      = vif.monitor_cb.trap_flush;
            item.trap_taken      = vif.monitor_cb.trap_taken;
            item.ie_trap         = vif.monitor_cb.ie_trap;       // NEW
            item.exception_taken = vif.monitor_cb.exception_taken;
            item.exception_code  = vif.monitor_cb.exception_code;
            item.interrupt_taken = vif.monitor_cb.interrupt_taken;
            item.interrupt_code  = vif.monitor_cb.interrupt_code;
            item.pc_location     = vif.monitor_cb.pc_location;
            item.mtval_data      = vif.monitor_cb.mtval_data;

            ap.write(item);
        end
    endtask

endclass : TrapHandler_monitor
