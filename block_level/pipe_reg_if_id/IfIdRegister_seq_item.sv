`ifndef IFIDREGISTER_SEQ_ITEM_SV
`define IFIDREGISTER_SEQ_ITEM_SV

// ============================================================
// FILE    : IfIdRegister_seq_item.sv
// DUT     : IfIdRegister
// PURPOSE : Transaction item — mirrors every DUT port.
// ============================================================

// Operation mode

//`include "uvm_macros.svh"     // ← ADD THIS
//import uvm_pkg::*;            // ← ADD THIS

typedef enum logic [1:0] {
    IFID_RESET  = 2'b00,
    IFID_FLUSH  = 2'b01,
    IFID_STALL  = 2'b10,
    IFID_NORMAL = 2'b11
} ifid_mode_e;

class IfIdRegister_seq_item extends uvm_sequence_item;

    // ── Randomisable INPUT fields ─────────────────────────────
    rand logic [31:0] instr_out_in;
    rand logic [31:0] pc_out_in;
    rand logic [31:0] pc_next_in;
    rand logic        buffer_empty_in;
    rand logic        if_id_flush_mux;
    rand logic        if_id_stall;
    rand logic        rst_n_val;

    // ── DUT OUTPUT fields (filled by monitor) ─────────────────
    logic [31:0] instr_out;
    logic [31:0] pc_out;
    logic [31:0] pc_next;
    logic        buffer_empty;
    logic [4:0]  instr_19_15;
    logic [4:0]  instr_24_20;

    // ── Expected output fields (scoreboard) ───────────────────
    logic [31:0] exp_instr_out;
    logic [31:0] exp_pc_out;
    logic [31:0] exp_pc_next;
    logic        exp_buffer_empty;

    // ── Decoded operation mode ────────────────────────────────
    ifid_mode_e op_mode;

    // ── Transaction metadata ──────────────────────────────────
    int unsigned trans_id;
    time timestamp;


    // ==========================================================
    // DEFAULT CONSTRAINTS
    // ==========================================================

    constraint rst_n_default_c {
        rst_n_val == 1'b1;
    }

    constraint flush_off_c {
        if_id_flush_mux == 1'b0;
    }

    constraint stall_off_c {
        if_id_stall == 1'b0;
    }

    constraint pc_align_c {
        pc_out_in[1:0]  == 2'b00;
        pc_next_in[1:0] == 2'b00;
    }

    constraint flush_stall_mutex_c {
        !(if_id_flush_mux && if_id_stall);
    }

    `uvm_object_utils_begin(IfIdRegister_seq_item)
        `uvm_field_int(instr_out_in,    UVM_ALL_ON)
        `uvm_field_int(pc_out_in,       UVM_ALL_ON)
        `uvm_field_int(pc_next_in,      UVM_ALL_ON)
        `uvm_field_int(buffer_empty_in, UVM_ALL_ON)
        `uvm_field_int(if_id_flush_mux, UVM_ALL_ON)
        `uvm_field_int(if_id_stall,     UVM_ALL_ON)
        `uvm_field_int(rst_n_val,       UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "IfIdRegister_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "mode=%s rst_n=%0b flush=%0b stall=%0b instr=%08h pc=%08h pcn=%08h buf=%0b",
            op_mode.name(), rst_n_val, if_id_flush_mux, if_id_stall,
            instr_out_in, pc_out_in, pc_next_in, buffer_empty_in);
    endfunction

    function ifid_mode_e get_mode();
    	if (!rst_n_val)       return IFID_RESET;
    	else if (if_id_flush_mux) return IFID_FLUSH;
    	else if (if_id_stall)     return IFID_STALL;
    	else                      return IFID_NORMAL;
    endfunction
endclass : IfIdRegister_seq_item

`endif // IFIDREGISTER_SEQ_ITEM_SV
