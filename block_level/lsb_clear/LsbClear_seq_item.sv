`ifndef LSBCLEAR_SEQ_ITEM_SV
`define LSBCLEAR_SEQ_ITEM_SV

class LsbClear_seq_item #(parameter WIDTH = 32, parameter ALU_OP_W = 6) extends uvm_sequence_item;
    `uvm_object_param_utils(LsbClear_seq_item #(WIDTH))

    // Inputs
    rand logic [WIDTH-1:0]    alu_result;
    rand logic [ALU_OP_W-1:0] alu_op;

    // Bias toward hitting ALU_JALR since it's 1-in-64 on pure random
    constraint c_op_dist {
        alu_op dist { `ALU_JALR := 40, [0:63] :/ 60 };
    }

    // Output (sampled by monitor)
    logic [WIDTH-1:0] jalr_pc;
    logic             instruction_address_misalign;

    function new(string name = "LsbClear_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("alu_result=0x%0h alu_op=%0d jalr_pc=0x%0h misalign=%0b",
                         alu_result, alu_op, jalr_pc, instruction_address_misalign);
    endfunction
endclass

`endif
