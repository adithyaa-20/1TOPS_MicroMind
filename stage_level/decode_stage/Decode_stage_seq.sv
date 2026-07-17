//==========================================================================
// decode_stage_seq.sv
// Low-level reusable sequences driving the decode-stage boundary.
// Called directly from test-level scenarios (see decode_stage_test.sv).
//==========================================================================

// -------------------------------------------------------------------
// Drives a single, fully specified transaction (directed use)
// -------------------------------------------------------------------
class decode_stage_directed_seq extends uvm_sequence #(decode_stage_seq_item);
    `uvm_object_utils(decode_stage_directed_seq)

    rand bit [31:0] instr_out;
    rand bit [31:0] result_ex;
    rand bit        reg_wr_ie;
    rand bit [4:0]  rd_ie;

    function new(string name = "decode_stage_directed_seq");
        super.new(name);
    endfunction

    task body();
        decode_stage_seq_item item;
        item = decode_stage_seq_item::type_id::create("item");
        start_item(item);
        item.instr_out = instr_out;
        item.result_ex = result_ex;
        item.reg_wr_ie = reg_wr_ie;
        item.rd_ie     = rd_ie;
        finish_item(item);
    endtask

endclass : decode_stage_directed_seq


// -------------------------------------------------------------------
// Drives N randomized transactions
// -------------------------------------------------------------------
class decode_stage_random_seq extends uvm_sequence #(decode_stage_seq_item);
    `uvm_object_utils(decode_stage_random_seq)

    rand int unsigned num_txns = 20;

    function new(string name = "decode_stage_random_seq");
        super.new(name);
    endfunction

    task body();
        decode_stage_seq_item item;
        repeat (num_txns) begin
            item = decode_stage_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_error("SEQ", "decode_stage_seq_item randomize failed")
            finish_item(item);
        end
    endtask

endclass : decode_stage_random_seq
