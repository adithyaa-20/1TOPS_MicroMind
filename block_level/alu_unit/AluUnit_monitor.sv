`ifndef ALUUNIT_MONITOR_SV
`define ALUUNIT_MONITOR_SV

class AluUnit_monitor extends uvm_monitor;
    `uvm_component_utils(AluUnit_monitor)

    virtual AluUnit_if vif;

    uvm_analysis_port #(AluUnit_seq_item) ap;

    function new(string name = "AluUnit_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual AluUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Could not get virtual interface from config DB")
    endfunction

    task run_phase(uvm_phase phase);
        AluUnit_seq_item item;
        forever begin
            // Wait for inputs to be driven (posedge + 1 settle cycle)
            @(vif.monitor_cb);
            @(vif.monitor_cb);

            item = AluUnit_seq_item::type_id::create("mon_item");
            item.data_1       = vif.monitor_cb.data_1;
            item.data_2       = vif.monitor_cb.data_2;
            item.alu_ctrl     = vif.monitor_cb.alu_ctrl;
            item.alu_result   = vif.monitor_cb.alu_result;
            item.branch_taken = vif.monitor_cb.branch_taken;
            item.misalign_load  = vif.monitor_cb.misalign_load;   // ADD
            item.misalign_store = vif.monitor_cb.misalign_store;  // ADD
            `uvm_info("MON", item.convert2string(), UVM_HIGH)
            ap.write(item);
        end
    endtask

endclass

`endif // ALUUNIT_MONITOR_SV	
