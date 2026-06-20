//-----------------------------------------------------------------------
// RegisterFile_monitor.sv
//-----------------------------------------------------------------------
class RegisterFile_monitor extends uvm_monitor;
    `uvm_component_utils(RegisterFile_monitor)

    virtual RegisterFile_if vif;
    uvm_analysis_port #(RegisterFile_seq_item) ap;

    function new(string name = "RegisterFile_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual RegisterFile_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for monitor via config_db")
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_seq_item item;
        forever begin
            @(posedge vif.clk);
            #1; // let combinational rd1/rd2 settle after the edge before sampling
            item = RegisterFile_seq_item::type_id::create("item");
            item.rst_n  = vif.rst_n;
            item.reg_wr = vif.reg_wr;
            item.rs1    = vif.rs1;
            item.rs2    = vif.rs2;
            item.rd     = vif.rd;
            item.wd     = vif.wd;
            item.rd1    = vif.rd1;
            item.rd2    = vif.rd2;
            ap.write(item);
        end
    endtask

endclass
