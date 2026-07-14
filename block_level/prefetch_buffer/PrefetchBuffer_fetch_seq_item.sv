//------------------------------------------------------------------------
// PrefetchBuffer_fetch_seq_item.sv
// Sequence item for Agent 1 - Fetch Agent.
// Drives {instr_fetch_out[31:0], PC_Current[31:0], fetch_valid}.
//------------------------------------------------------------------------
class PrefetchBuffer_fetch_seq_item extends uvm_sequence_item;

    rand bit        fetch_valid;
    rand bit [31:0] instr_fetch_out;
    rand bit [31:0] PC_Current;

    // Data pattern selector used by corner-case / CRand data-pattern tests.
    // 0 = fully random, 1 = all_zero, 2 = all_ones, 3 = alternating (0xAAAA_AAAA/0x5555_5555)
    rand bit [1:0]  data_pattern;

    constraint c_default_valid {
        fetch_valid dist { 1 := 80, 0 := 20 };
    }

    constraint c_default_pattern {
        data_pattern dist { 0 := 70, 1 := 10, 2 := 10, 3 := 10 };
    }

    `uvm_object_utils_begin(PrefetchBuffer_fetch_seq_item)
        `uvm_field_int(fetch_valid,     UVM_ALL_ON)
        `uvm_field_int(instr_fetch_out, UVM_ALL_ON)
        `uvm_field_int(PC_Current,      UVM_ALL_ON)
        `uvm_field_int(data_pattern,    UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "PrefetchBuffer_fetch_seq_item");
        super.new(name);
    endfunction

    function void post_randomize();
        case (data_pattern)
            2'd1: instr_fetch_out = 32'h0000_0000;
            2'd2: instr_fetch_out = 32'hFFFF_FFFF;
            2'd3: instr_fetch_out = ($urandom_range(0,1)) ? 32'hAAAA_AAAA : 32'h5555_5555;
            default: ; // leave fully random value from randomize()
        endcase
    endfunction

    function string convert2string();
        return $sformatf("valid=%0b instr=0x%08h pc=0x%08h pattern=%0d",
                          fetch_valid, instr_fetch_out, PC_Current, data_pattern);
    endfunction

endclass : PrefetchBuffer_fetch_seq_item
