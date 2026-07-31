`ifndef LSBCLEAR_MONITOR_SV
`define LSBCLEAR_MONITOR_SV

class LsbClear_monitor #(parameter WIDTH = 32) extends uvm_monitor;
    `uvm_component_param_utils(LsbClear_monitor #(WIDTH))

    virtual LsbClear_if #(WIDTH) vif;
    uvm_analysis_port #(LsbClear_seq_item #(WIDTH)) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual LsbClear_if #(WIDTH))::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "LsbClear_monitor: vif not found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        LsbClear_seq_item #(WIDTH) trans;
        forever begin
            @(posedge vif.clk);
            #1; // small delay to let combinational outputs settle
            trans = LsbClear_seq_item #(WIDTH)::type_id::create("trans");
            trans.alu_result                   = vif.alu_result;
            trans.alu_op                       = vif.alu_op;
            trans.jalr_pc                      = vif.jalr_pc;
            trans.instruction_address_misalign = vif.instruction_address_misalign;
            ap.write(trans);
        end
    endtask
endclass

`endif
