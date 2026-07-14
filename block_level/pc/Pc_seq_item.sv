`ifndef PC_SEQ_ITEM_SV
`define PC_SEQ_ITEM_SV

class Pc_seq_item extends uvm_sequence_item;

    // Stimulus
    rand bit                      rst_n;
    rand bit [`PC_SRC_WIDTH-1:0]  pc_src;
    rand bit                      pc_freeze;
    rand bit                      buffer_full;
    rand bit [`PC_WIDTH-1:0]      pc_target;
    rand bit [`PC_WIDTH-1:0]      jalr_pc;
    rand bit [`PC_WIDTH-1:0]      mret_pc;
    rand bit [`PC_WIDTH-1:0]      trap_pc;

    // DUT response (filled in by monitor)
    bit [`PC_WIDTH-1:0]           pc_current;
    bit [`PC_WIDTH-1:0]           pc_next_in;

    `uvm_object_utils_begin(Pc_seq_item)
        `uvm_field_int(rst_n,       UVM_ALL_ON)
        `uvm_field_int(pc_src,      UVM_ALL_ON)
        `uvm_field_int(pc_freeze,   UVM_ALL_ON)
        `uvm_field_int(buffer_full, UVM_ALL_ON)
        `uvm_field_int(pc_target,   UVM_ALL_ON)
        `uvm_field_int(jalr_pc,     UVM_ALL_ON)
        `uvm_field_int(mret_pc,     UVM_ALL_ON)
        `uvm_field_int(trap_pc,     UVM_ALL_ON)
        `uvm_field_int(pc_current,  UVM_ALL_ON)
        `uvm_field_int(pc_next_in,  UVM_ALL_ON)
    `uvm_object_utils_end

    // Keep pc_src within legal encodings most of the time so directed
    // random tests still exercise real mux paths instead of the default arm
    constraint c_pc_src_legal {
        pc_src inside {`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
    }

    function new(string name = "Pc_seq_item");
        super.new(name);
    endfunction

endclass

`endif
