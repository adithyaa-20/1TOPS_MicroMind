`ifndef PCSRCCTRLUNIT_SEQ_ITEM_SV
`define PCSRCCTRLUNIT_SEQ_ITEM_SV

class PcSrcCtrlUnit_seq_item extends uvm_sequence_item;
    `uvm_object_utils(PcSrcCtrlUnit_seq_item)

    // Stimulus fields
    rand logic [6:0] op_code_ie;
    rand logic       branch_taken;
    rand logic       trap_taken;
    rand logic       inst_decoder_mret;

    // Response field
    logic [2:0] pc_src;

    // Constraints
    constraint valid_opcode_c {
        op_code_ie inside {
            7'b1100011, // BTYPE
            7'b1101111, // JAL
            7'b1100111, // JALR
            7'b0000000, // default/other
            7'b0010000  // bit[4]=1 toggle coverage
        };
    }

    function new(string name = "PcSrcCtrlUnit_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "op_code_ie=%07b branch_taken=%0b trap_taken=%0b mret=%0b | pc_src=%03b",
            op_code_ie, branch_taken, trap_taken, inst_decoder_mret, pc_src
        );
    endfunction

endclass

`endif
