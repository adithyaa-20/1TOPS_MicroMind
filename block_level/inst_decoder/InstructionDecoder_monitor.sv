`ifndef INSTRUCTIONDECODER_MONITOR_SV
`define INSTRUCTIONDECODER_MONITOR_SV

class InstructionDecoder_monitor extends uvm_monitor;
    `uvm_component_utils(InstructionDecoder_monitor)

    virtual InstructionDecoder_if vif;

    uvm_analysis_port #(InstructionDecoder_seq_item) ap;

    function new(string name = "InstructionDecoder_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual InstructionDecoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("MON", "Could not get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        InstructionDecoder_seq_item txn;
        forever begin
            // Sample every time inst_out changes (combinational DUT)
            @(vif.inst_out);
            #1; // wait for combinational outputs to settle
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            sample_outputs(txn);
            ap.write(txn);
        end
    endtask

    function void sample_outputs(InstructionDecoder_seq_item txn);
        txn.inst_out     = vif.inst_out;
        txn.op_code      = vif.op_code;
        txn.fn_3         = vif.fn_3;
        txn.fn_7         = vif.fn_7;
        txn.rs_1         = vif.rs_1;
        txn.rs_2         = vif.rs_2;
        txn.rd           = vif.rd;
        txn.imm          = vif.imm;
        txn.zimm         = vif.zimm;
        txn.csr_imm_sel  = vif.csr_imm_sel;
        txn.illegal_inst = vif.illegal_inst;
        txn.ecall        = vif.ecall;
        txn.ebreak       = vif.ebreak;
        txn.csr_enable   = vif.csr_enable;
        txn.mret         = vif.mret;
    endfunction

endclass : InstructionDecoder_monitor

`endif // INSTRUCTIONDECODER_MONITOR_SV
