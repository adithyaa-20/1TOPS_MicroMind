`ifndef ALUUNIT_DRIVER_SV
`define ALUUNIT_DRIVER_SV

class AluUnit_driver extends uvm_driver #(AluUnit_seq_item);
    `uvm_component_utils(AluUnit_driver)

    virtual AluUnit_if vif;

    function new(string name = "AluUnit_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual AluUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Could not get virtual interface from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        AluUnit_seq_item item;

        // Initialise outputs
        vif.driver_cb.data_1    <= '0;
        vif.driver_cb.data_2    <= '0;
        vif.driver_cb.alu_ctrl  <= '0;
        vif.driver_cb.txn_valid <= 1'b0;

        forever begin
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    // ALU is combinational: drive on one edge, outputs are stable by the
    // next edge, which is where the monitor samples (txn_valid == 1).
    task drive_item(AluUnit_seq_item item);
        @(vif.driver_cb);
        vif.driver_cb.data_1    <= item.data_1;
        vif.driver_cb.data_2    <= item.data_2;
        vif.driver_cb.alu_ctrl  <= item.alu_ctrl;
        vif.driver_cb.txn_valid <= 1'b1;
        @(vif.driver_cb);                       // monitor samples at this edge
        vif.driver_cb.txn_valid <= 1'b0;
        `uvm_info("DRV",
            $sformatf("Drove: ctrl=%0d d1=0x%08h d2=0x%08h",
                      item.alu_ctrl, item.data_1, item.data_2),
            UVM_HIGH)
    endtask

endclass

`endif // ALUUNIT_DRIVER_SV
