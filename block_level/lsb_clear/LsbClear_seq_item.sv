`ifndef LSBCLEAR_SEQ_ITEM_SV
`define LSBCLEAR_SEQ_ITEM_SV

class LsbClear_seq_item #(parameter WIDTH = 32) extends uvm_sequence_item;
    `uvm_object_param_utils(LsbClear_seq_item #(WIDTH))

    // Input
    rand logic [WIDTH-1:0] alu_result;

    // Output (sampled by monitor)
    logic [WIDTH-1:0] jalr_pc;
    logic             instruction_address_misalign;

    // No default constraint — allow full random to hit all toggle/cond bins

    function new(string name = "LsbClear_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("alu_result=0x%0h jalr_pc=0x%0h misalign=%0b",
                         alu_result, jalr_pc, instruction_address_misalign);
    endfunction
endclass

`endif
