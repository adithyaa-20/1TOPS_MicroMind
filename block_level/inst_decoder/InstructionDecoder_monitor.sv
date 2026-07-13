`ifndef INSTRUCTIONDECODER_MONITOR_SV
`define INSTRUCTIONDECODER_MONITOR_SV

class InstructionDecoder_monitor extends uvm_monitor;

    `uvm_component_utils(InstructionDecoder_monitor)

    virtual InstructionDecoder_if vif;

    uvm_analysis_port #(InstructionDecoder_seq_item) item_collected_port;

    function new(string name = "InstructionDecoder_monitor", uvm_component parent = null);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual InstructionDecoder_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for monitor")
    endfunction

    task run_phase(uvm_phase phase);
        InstructionDecoder_seq_item item;

        forever begin
            @(posedge vif.clk);
            #2; // sample after combinational logic has settled

            item = InstructionDecoder_seq_item::type_id::create("item");

            item.inst_out     = vif.inst_out;
            item.op_code      = vif.op_code;
            item.fn_3         = vif.fn_3;
            item.fn_7         = vif.fn_7;
            item.rs_1         = vif.rs_1;
            item.rs_2         = vif.rs_2;
            item.rd           = vif.rd;
            item.imm          = vif.imm;
            item.zimm         = vif.zimm;
            item.csr_imm_sel  = vif.csr_imm_sel;
            item.illegal_inst = vif.illegal_inst;
            item.ecall        = vif.ecall;
            item.ebreak       = vif.ebreak;
            item.csr_enable   = vif.csr_enable;
            item.mret         = vif.mret;

            item_collected_port.write(item);
        end
    endtask

endclass

`endif
