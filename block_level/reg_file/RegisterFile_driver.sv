//-----------------------------------------------------------------------
// RegisterFile_driver.sv
//-----------------------------------------------------------------------
class RegisterFile_driver extends uvm_driver #(RegisterFile_seq_item);
    `uvm_component_utils(RegisterFile_driver)

    virtual RegisterFile_if vif;

    function new(string name = "RegisterFile_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual RegisterFile_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for driver via config_db")
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_seq_item req;

        // hold off driving until the DUT comes out of reset
        @(posedge vif.rst_n);

        forever begin
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    task drive_item(RegisterFile_seq_item item);
        @(posedge vif.clk);
        vif.reg_wr <= item.reg_wr;
        vif.rs1    <= item.rs1;
        vif.rs2    <= item.rs2;
        vif.rd     <= item.rd;
        vif.wd     <= item.wd;
    endtask

endclass
