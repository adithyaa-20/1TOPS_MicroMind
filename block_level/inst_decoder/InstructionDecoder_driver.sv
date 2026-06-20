`ifndef INSTRUCTIONDECODER_DRIVER_SV
`define INSTRUCTIONDECODER_DRIVER_SV

class InstructionDecoder_driver extends uvm_driver #(InstructionDecoder_seq_item);
    `uvm_component_utils(InstructionDecoder_driver)

    virtual InstructionDecoder_if vif;

    function new(string name = "InstructionDecoder_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual InstructionDecoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("DRV", "Could not get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        InstructionDecoder_seq_item txn;
        // Drive a known reset value first
        vif.inst_out = 32'h0000_0013; // NOP (ADDI x0,x0,0)
        forever begin
            seq_item_port.get_next_item(txn);
            drive_item(txn);
            seq_item_port.item_done();
        end
    endtask

    task drive_item(InstructionDecoder_seq_item txn);
        // Combinational DUT: assign the input, then hold for a full clock
        // period so any @(posedge clk) sampling (e.g. concurrent assertions)
        // is guaranteed to see this value at least once.
        vif.inst_out = txn.inst_out;
        @(posedge vif.clk);
        #1; // propagation delay for combinational settling
    endtask

endclass : InstructionDecoder_driver

`endif // INSTRUCTIONDECODER_DRIVER_SV
