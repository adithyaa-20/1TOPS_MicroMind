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
    logic                  ie_trap;            // NEW
    logic                  exception_taken;
    logic [3:0]            exception_code;
    logic                  interrupt_taken;
    logic [3:0]            interrupt_code;
    logic [DATA_WIDTH-1:0] pc_location;
    logic [DATA_WIDTH-1:0] mtval_data;

    // ---------- Toggle-unlock mode ----------
    // 1 = PC alignment / jalr alignment / mie_bits legal-value
    // constraints are released (wide random mie_bits, unaligned PCs).
    bit toggle_mode = 0;

    // ---------- Constraints ----------

    // At most ONE exception/interrupt source active (priority sequences
    // switch this off with constraint_mode(0))
    constraint c_one_hot_exception {
        $onehot0({illegal_inst, misalign_load, misalign_store,
                  load_fault, store_fault, instruction_access_fault,
                  ecall, ebreak, instruction_address_misalign,
                  irq_external, irq_timer, irq_software});
    }

    constraint c_pc_aligned {
        if (!toggle_mode) {
            if_id_pc_out[1:0] == 2'b00;
            id_ex_pc_out[1:0] == 2'b00;
            current_pc[1:0]   == 2'b00;
        }
    }

    constraint c_jalr_misalign {
        if (instruction_address_misalign)
            jalr_pc[1:0] != 2'b00;
        else if (!toggle_mode)
            jalr_pc[1:0] == 2'b00;
    }

    constraint c_bad_addr {
        if (misalign_load || misalign_store || load_fault || store_fault)
            bad_address != 0;
    }

    // mie_bits: legal single values, pairwise / triple combinations, MIE, 0
    constraint c_mie_bits {
        if (!toggle_mode)
            mie_bits inside {`MIE, `MEIE, `MTIE, `MSIE, 32'd0,
                             (`MEIE | `MTIE), (`MEIE | `MSIE), (`MTIE | `MSIE),
                             (`MEIE | `MTIE | `MSIE)};
    }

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
        ie_trap                      = rhs_.ie_trap;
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
        return (super.do_compare(rhs, comparer)         &&
                trap_flush      == rhs_.trap_flush      &&
                trap_taken      == rhs_.trap_taken      &&
                ie_trap         == rhs_.ie_trap         &&
                exception_taken == rhs_.exception_taken &&
                exception_code  == rhs_.exception_code  &&
                interrupt_taken == rhs_.interrupt_taken &&
                interrupt_code  == rhs_.interrupt_code  &&
                pc_location     == rhs_.pc_location     &&
                mtval_data      == rhs_.mtval_data);
    endfunction

    // ---------- convert2string ----------
    function string convert2string();
        string s;
        s = $sformatf("| ext=%0b tmr=%0b sw=%0b gmie=%0b mie=%08h | ill=%0b iaf=%0b iam=%0b ecall=%0b ebrk=%0b | ml=%0b ms=%0b lf=%0b sf=%0b | ifid=%08h idex=%08h cur=%08h jalr=%08h inst=%08h bad=%08h",
                      irq_external, irq_timer, irq_software, global_mie, mie_bits,
                      illegal_inst, instruction_access_fault, instruction_address_misalign, ecall, ebreak,
                      misalign_load, misalign_store, load_fault, store_fault,
                      if_id_pc_out, id_ex_pc_out, current_pc, jalr_pc, inst_out, bad_address);
        s = {s, $sformatf(" => trap=%0b flush=%0b ie_trap=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc_loc=%08h mtval=%08h",
                      trap_taken, trap_flush, ie_trap, exception_taken, exception_code,
                      interrupt_taken, interrupt_code, pc_location, mtval_data)};
        return s;
    endfunction

endclass : TrapHandler_seq_item
