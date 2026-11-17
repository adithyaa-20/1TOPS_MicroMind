// =============================================================================
// CsrUnit_driver.sv
// decode_driver / trap_driver / irq_driver.
// decode/trap drivers drive on the interface's negedge clocking block.
// RTL-sync change: decode_driver also drives instret_commit.
// =============================================================================

class decode_driver extends uvm_driver #(csr_decode_seq_item);
    `uvm_component_utils(decode_driver)

    virtual CsrUnit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual CsrUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("DECODE_DRV", "virtual interface not set for decode_driver")
    endfunction

    task run_phase(uvm_phase phase);
        csr_decode_seq_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.drv_cb);
            vif.drv_cb.csr_enable     <= tr.csr_enable;
            vif.drv_cb.csr_addr       <= tr.csr_addr;
            vif.drv_cb.funct3         <= tr.funct3;
            vif.drv_cb.mret           <= tr.mret;
            vif.drv_cb.rd_1           <= tr.rd_1;
            vif.drv_cb.csr_imm_sel    <= tr.csr_imm_sel;
            vif.drv_cb.zimm           <= tr.zimm;
            vif.drv_cb.instret_commit <= tr.instret_commit;   // NEW
            seq_item_port.item_done();
        end
    endtask

endclass : decode_driver


class trap_driver extends uvm_driver #(csr_trap_seq_item);
    `uvm_component_utils(trap_driver)

    virtual CsrUnit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual CsrUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("TRAP_DRV", "virtual interface not set for trap_driver")
    endfunction

    task run_phase(uvm_phase phase);
        csr_trap_seq_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.drv_cb);
            vif.drv_cb.exception_taken <= tr.exception_taken;
            vif.drv_cb.exception_code  <= tr.exception_code;
            vif.drv_cb.interrupt_taken <= tr.interrupt_taken;
            vif.drv_cb.interrupt_code  <= tr.interrupt_code;
            vif.drv_cb.pc_location     <= tr.pc_location;
            vif.drv_cb.mtval_data      <= tr.mtval_data;
            seq_item_port.item_done();
        end
    endtask

endclass : trap_driver


// irq_driver: transitions asynchronously to clk (off-clock edges)
class irq_driver extends uvm_driver #(csr_irq_seq_item);
    `uvm_component_utils(irq_driver)

    virtual CsrUnit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual CsrUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("IRQ_DRV", "virtual interface not set for irq_driver")
    endfunction

    task run_phase(uvm_phase phase);
        csr_irq_seq_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            #(($urandom_range(0, 3) * 1ns) + 0.3ns);
            vif.irq_software <= tr.irq_software;
            vif.irq_timer    <= tr.irq_timer;
            vif.irq_external <= tr.irq_external;
            seq_item_port.item_done();
        end
    endtask

endclass : irq_driver
