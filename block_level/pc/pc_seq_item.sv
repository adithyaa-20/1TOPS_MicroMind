`ifndef PC_SEQ_ITEM_SV
`define PC_SEQ_ITEM_SV

// ============================================================
// FILE    : pc_seq_item.sv
// PURPOSE : PC block transaction — extends riscv_base_seq_item
//           Adds PC-specific input and output fields
// ============================================================

class pc_seq_item extends riscv_base_seq_item;

    // ── PC-SPECIFIC INPUTS ───────────────────────────────────
    rand bit        rst_in;          // reset signal
    rand bit        pc_freeze_in;    // explicit freeze
    rand bit        buf_full_in;     // buffer full freeze
    rand bit [2:0]  pc_src_in;       // mux select 000-100
    rand bit [31:0] mret_pc_in;      // MRET return address
    rand bit [31:0] trap_pc_in;      // trap handler address
    rand bit [31:0] pc_target_in;    // branch target
    rand bit [31:0] jalr_pc_in;      // JALR target

    // ── PC-SPECIFIC OUTPUTS (captured from DUT) ──────────────
    bit [31:0] pc_current_out;       // observed PC_Current
    bit [31:0] pc_next_out;          // observed PC_NEXT
    bit        newpc_freeze_out;     // OR(pc_freeze,buf_full)

    // ── UVM FACTORY REGISTRATION ─────────────────────────────
    `uvm_object_utils_begin(pc_seq_item)
        `uvm_field_int(rst_in,          UVM_ALL_ON)
        `uvm_field_int(pc_freeze_in,    UVM_ALL_ON)
        `uvm_field_int(buf_full_in,     UVM_ALL_ON)
        `uvm_field_int(pc_src_in,       UVM_ALL_ON)
        `uvm_field_int(mret_pc_in,      UVM_ALL_ON)
        `uvm_field_int(trap_pc_in,      UVM_ALL_ON)
        `uvm_field_int(pc_target_in,    UVM_ALL_ON)
        `uvm_field_int(jalr_pc_in,      UVM_ALL_ON)
        `uvm_field_int(pc_current_out,  UVM_ALL_ON)
        `uvm_field_int(pc_next_out,     UVM_ALL_ON)
        `uvm_field_int(newpc_freeze_out,UVM_ALL_ON)
    `uvm_object_utils_end

    // ── CONSTRUCTOR ──────────────────────────────────────────
    function new(string name = "pc_seq_item");
        super.new(name);
        trans_type = "PC";
    endfunction

    // ── CONSTRAINTS ──────────────────────────────────────────

    // Default: valid pc_src range (can be overridden per test)
    constraint valid_pc_src_c {
        pc_src_in inside {[3'b000 : 3'b111]};
    }

    // All 32-bit target addresses must be 4-byte aligned
    constraint word_align_c {
        mret_pc_in[1:0]   == 2'b00;
         trap_pc_in[1:0]   == 2'b00;
        pc_target_in[1:0] == 2'b00;
        jalr_pc_in[1:0]   == 2'b00;
    }

    // Default: no reset, no freeze
    constraint default_idle_c {
        soft rst_in == 1'b0;
        soft pc_freeze_in == 1'b0;
        soft buf_full_in  == 1'b0;
    }

    // ── DISPLAY ──────────────────────────────────────────────
    virtual function void display(string tag = "PC_TX");
        `uvm_info(tag, $sformatf(
            "\n────────────────────────────────────\
             \n RST      : %0b  FREEZE: %0b  BUFFULL: %0b\
             \n PC_SRC   : %03b\
             \n MRET_PC  : 0x%08h\
             \n TRAP_PC  : 0x%08h\
             \n PC_TARGET: 0x%08h\
             \n JALR_PC  : 0x%08h\
             \n PC_CURR  : 0x%08h (actual)\
             \n EXPECTED : 0x%08h\
             \n PC_NEXT  : 0x%08h\
             \n RESULT   : %s\
             \n────────────────────────────────────",
            rst_in, pc_freeze_in, buf_full_in,
            pc_src_in,
            mret_pc_in, trap_pc_in, pc_target_in, jalr_pc_in,
            pc_current_out, expected,
            pc_next_out,
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction

endclass

`endif
