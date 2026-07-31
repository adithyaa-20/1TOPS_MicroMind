`ifndef LSBCLEAR_DRIVER_SV
`define LSBCLEAR_DRIVER_SV

class LsbClear_driver #(parameter WIDTH = 32) extends uvm_driver #(LsbClear_seq_item #(WIDTH));
    `uvm_component_param_utils(LsbClear_driver #(WIDTH))

    virtual LsbClear_if #(WIDTH) vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual LsbClear_if #(WIDTH))::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "LsbClear_driver: vif not found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        LsbClear_seq_item #(WIDTH) req;
        forever begin
            seq_item_port.get_next_item(req);
            @(posedge vif.clk);
            vif.alu_result <= req.alu_result;
            vif.alu_op     <= req.alu_op;
            @(posedge vif.clk);   // one cycle for combinational output to settle
            seq_item_port.item_done();
        end
    endtask
endclass

`endif
