//------------------------------------------------------------------------
// PrefetchBuffer_decode_seq_item.sv
// Sequence item for Agent 2 - Decode Agent. Simple single-bit driver.
//------------------------------------------------------------------------
class PrefetchBuffer_decode_seq_item extends uvm_sequence_item;

    rand bit read_enable;

    constraint c_default_read {
        read_enable dist { 1 := 80, 0 := 20 };
    }

    `uvm_object_utils_begin(PrefetchBuffer_decode_seq_item)
        `uvm_field_int(read_enable, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "PrefetchBuffer_decode_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("read_enable=%0b", read_enable);
    endfunction

endclass : PrefetchBuffer_decode_seq_item
