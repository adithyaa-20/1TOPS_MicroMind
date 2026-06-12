// ============================================================
// TrapHandler_driver.sv — UVM Driver
// ============================================================

class TrapHandler_driver extends uvm_driver #(TrapHandler_seq_item);

    `uvm_component_utils(TrapHandler_driver)

    virtual TrapHandler_if vif;

    function new(string name = "TrapHandler_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual TrapHandler_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRIVER", "Could not get virtual interface from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        TrapHandler_seq_item item;
        // Drive safe defaults at time zero
        drive_defaults();
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    task drive_defaults();
        vif.driver_cb.illegal_inst                 <= 1'b0;
        vif.driver_cb.misalign_load                <= 1'b0;
        vif.driver_cb.misalign_store               <= 1'b0;
        vif.driver_cb.load_fault                   <= 1'b0;
        vif.driver_cb.store_fault                  <= 1'b0;
        vif.driver_cb.instruction_access_fault     <= 1'b0;
        vif.driver_cb.if_id_pc_out                 <= '0;
        vif.driver_cb.id_ex_pc_out                 <= '0;
        vif.driver_cb.current_pc                   <= '0;
        vif.driver_cb.jalr_pc                      <= '0;
        vif.driver_cb.ecall                        <= 1'b0;
        vif.driver_cb.ebreak                       <= 1'b0;
        vif.driver_cb.irq_external                 <= 1'b0;
        vif.driver_cb.irq_timer                    <= 1'b0;
        vif.driver_cb.irq_software                 <= 1'b0;
        vif.driver_cb.inst_out                     <= '0;
        vif.driver_cb.global_mie                   <= 1'b0;
        vif.driver_cb.bad_address                  <= '0;
        vif.driver_cb.instruction_address_misalign <= 1'b0;
        vif.driver_cb.mie_bits                     <= '0;
    endtask

    task drive_item(TrapHandler_seq_item item);
        @(vif.driver_cb);
        vif.driver_cb.illegal_inst                 <= item.illegal_inst;
        vif.driver_cb.misalign_load                <= item.misalign_load;
        vif.driver_cb.misalign_store               <= item.misalign_store;
        vif.driver_cb.load_fault                   <= item.load_fault;
        vif.driver_cb.store_fault                  <= item.store_fault;
        vif.driver_cb.instruction_access_fault     <= item.instruction_access_fault;
        vif.driver_cb.if_id_pc_out                 <= item.if_id_pc_out;
        vif.driver_cb.id_ex_pc_out                 <= item.id_ex_pc_out;
        vif.driver_cb.current_pc                   <= item.current_pc;
        vif.driver_cb.jalr_pc                      <= item.jalr_pc;
        vif.driver_cb.ecall                        <= item.ecall;
        vif.driver_cb.ebreak                       <= item.ebreak;
        vif.driver_cb.irq_external                 <= item.irq_external;
        vif.driver_cb.irq_timer                    <= item.irq_timer;
        vif.driver_cb.irq_software                 <= item.irq_software;
        vif.driver_cb.inst_out                     <= item.inst_out;
        vif.driver_cb.global_mie                   <= item.global_mie;
        vif.driver_cb.bad_address                  <= item.bad_address;
        vif.driver_cb.instruction_address_misalign <= item.instruction_address_misalign;
        vif.driver_cb.mie_bits                     <= item.mie_bits;
        // TrapHandler is combinational — one cycle per transaction
        @(vif.driver_cb);
    endtask

endclass : TrapHandler_driver
