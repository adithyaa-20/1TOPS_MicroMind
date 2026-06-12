// ============================================================
// TrapHandler_seq_item.sv — UVM sequence item (transaction)
// ============================================================

`include "header.vh"

class TrapHandler_seq_item extends uvm_sequence_item;

    `uvm_object_utils(TrapHandler_seq_item)

    parameter DATA_WIDTH = 32;

    // ---------- Stimulus fields ----------
    rand logic                  illegal_inst;
    rand logic                  misalign_load;
    rand logic                  misalign_store;
    rand logic                  load_fault;
    rand logic                  store_fault;
    rand logic                  instruction_access_fault;
    rand logic [DATA_WIDTH-1:0] if_id_pc_out;
    rand logic [DATA_WIDTH-1:0] id_ex_pc_out;
    rand logic [DATA_WIDTH-1:0] current_pc;
    rand logic [DATA_WIDTH-1:0] jalr_pc;
    rand logic                  ecall;
    rand logic                  ebreak;
    rand logic                  irq_external;
    rand logic                  irq_timer;
    rand logic                  irq_software;
    rand logic [DATA_WIDTH-1:0] inst_out;
    rand logic                  global_mie;
    rand logic [DATA_WIDTH-1:0] bad_address;
    rand logic                  instruction_address_misalign;
    rand logic [DATA_WIDTH-1:0] mie_bits;

    // ---------- Response fields ----------
    logic                  trap_flush;
    logic                  trap_taken;
    logic                  exception_taken;
    logic [3:0]            exception_code;
    logic                  interrupt_taken;
    logic [3:0]            interrupt_code;
    logic [DATA_WIDTH-1:0] pc_location;
    logic [DATA_WIDTH-1:0] mtval_data;

    // ---------- Toggle-unlock mode ----------
    // When set to 1 by a toggle-walk sequence, c_pc_aligned is
    // soft-disabled so post-randomize bit assignments can override
    // the [1:0] fields without a constraint conflict.
    bit toggle_mode = 0;

    // ---------- Constraints ----------

    // Ensure at most ONE exception/interrupt source is active at a time
    constraint c_one_hot_exception {
        $onehot0({illegal_inst, misalign_load, misalign_store,
                  load_fault, store_fault, instruction_access_fault,
                  ecall, ebreak, instruction_address_misalign,
                  irq_external, irq_timer, irq_software});
    }

    // PC values word-aligned (LSBs = 0) — disabled in toggle_mode so
    // the pc-toggle walker can drive every bit including [1:0]
    constraint c_pc_aligned {
        if (!toggle_mode) {
            if_id_pc_out[1:0] == 2'b00;
            id_ex_pc_out[1:0] == 2'b00;
            current_pc[1:0]   == 2'b00;
        }
    }

    // jalr_pc misaligned when instruction_address_misalign is set
    constraint c_jalr_misalign {
        if (instruction_address_misalign)
            jalr_pc[1:0] != 2'b00;
        else if (!toggle_mode)
            jalr_pc[1:0] == 2'b00;
    }

    // bad_address: non-zero when a memory fault is active
    constraint c_bad_addr {
        if (misalign_load || misalign_store || load_fault || store_fault)
            bad_address != 0;
    }

    // mie_bits takes one of the four legal values
    constraint c_mie_bits {
	    if (!toggle_mode)
                 mie_bits inside {`MIE, `MEIE, `MTIE, `MSIE, 32'd0};
    }

    // global_mie usually enabled for interrupt testing
    constraint c_global_mie {
        global_mie dist {1 := 70, 0 := 30};
    }

    // ---------- Constructor ----------
    function new(string name = "TrapHandler_seq_item");
        super.new(name);
    endfunction

    // ---------- do_copy ----------
    function void do_copy(uvm_object rhs);
        TrapHandler_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            `uvm_fatal("SEQ_ITEM", "Cast failed in do_copy")
        super.do_copy(rhs);
        illegal_inst                 = rhs_.illegal_inst;
        misalign_load                = rhs_.misalign_load;
        misalign_store               = rhs_.misalign_store;
        load_fault                   = rhs_.load_fault;
        store_fault                  = rhs_.store_fault;
        instruction_access_fault     = rhs_.instruction_access_fault;
        if_id_pc_out                 = rhs_.if_id_pc_out;
        id_ex_pc_out                 = rhs_.id_ex_pc_out;
        current_pc                   = rhs_.current_pc;
        jalr_pc                      = rhs_.jalr_pc;
        ecall                        = rhs_.ecall;
        ebreak                       = rhs_.ebreak;
        irq_external                 = rhs_.irq_external;
        irq_timer                    = rhs_.irq_timer;
        irq_software                 = rhs_.irq_software;
        inst_out                     = rhs_.inst_out;
        global_mie                   = rhs_.global_mie;
        bad_address                  = rhs_.bad_address;
        instruction_address_misalign = rhs_.instruction_address_misalign;
        mie_bits                     = rhs_.mie_bits;
        trap_flush                   = rhs_.trap_flush;
        trap_taken                   = rhs_.trap_taken;
        exception_taken              = rhs_.exception_taken;
        exception_code               = rhs_.exception_code;
        interrupt_taken              = rhs_.interrupt_taken;
        interrupt_code               = rhs_.interrupt_code;
        pc_location                  = rhs_.pc_location;
        mtval_data                   = rhs_.mtval_data;
        toggle_mode                  = rhs_.toggle_mode;
    endfunction

    // ---------- do_compare ----------
    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        TrapHandler_seq_item rhs_;
        if (!$cast(rhs_, rhs)) return 0;
        return (super.do_compare(rhs, comparer)       &&
                trap_flush      == rhs_.trap_flush     &&
                trap_taken      == rhs_.trap_taken     &&
                exception_taken == rhs_.exception_taken &&
                exception_code  == rhs_.exception_code &&
                interrupt_taken == rhs_.interrupt_taken &&
                interrupt_code  == rhs_.interrupt_code &&
                pc_location     == rhs_.pc_location    &&
                mtval_data      == rhs_.mtval_data);
    endfunction

    // ---------- convert2string ----------
    function string convert2string();
        return $sformatf(
            "| irq_ext=%0b irq_tmr=%0b irq_sw=%0b | global_mie=%0b mie_bits=%08h | \
ill=%0b iaf=%0b iam=%0b ecall=%0b ebreak=%0b | \
ml=%0b ms=%0b lf=%0b sf=%0b | \
=> trap_taken=%0b trap_flush=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc_loc=%08h mtval=%08h",
            irq_external, irq_timer, irq_software,
            global_mie, mie_bits,
            illegal_inst, instruction_access_fault, instruction_address_misalign, ecall, ebreak,
            misalign_load, misalign_store, load_fault, store_fault,
            trap_taken, trap_flush, exception_taken, exception_code,
            interrupt_taken, interrupt_code, pc_location, mtval_data);
    endfunction

endclass : TrapHandler_seq_item
