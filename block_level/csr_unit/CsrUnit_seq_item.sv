// =============================================================================
// CsrUnit_seq_item.sv
// UVM sequence items — one per agent (Section 3.1) — plus the monitor's
// combined transaction used for scoreboard/coverage broadcast.
// =============================================================================

// -----------------------------------------------------------------------
// Agent 1 : decode-stage CSR instruction interface
// -----------------------------------------------------------------------
class csr_decode_seq_item extends uvm_sequence_item;

    rand bit          csr_enable;
    rand bit [11:0]   csr_addr;
    rand bit [2:0]    funct3;
    rand bit          mret;
    rand bit [31:0]   rd_1;         // == csr_wdata_in (csr_imm_sel forced 0)

    // NOTE: previously plain (non-rand) fields hardcoded to 0. That made
    // them fixed CONSTANTS to the solver -- any inline `with{}` override
    // trying to set csr_imm_sel==1 (e.g. the Rev 2 mux tests) hit
    // "0 == 1", an unsatisfiable constraint, causing randomize() to fail
    // on essentially every mux-directed write (Error-[CNST-CIF] /
    // UVM_ERROR [VSEQ] randomize failed). Now genuinely `rand`, with a
    // `soft` default of 0 so do_write()/do_write_and_mret()/
    // do_write_and_trap() (used by the original 46 TCs, none of which
    // mention csr_imm_sel in their own with{} blocks) still default to
    // the rd_1 path and stay behaviourally identical to before -- while
    // do_write_mux() and any other explicit override can now actually
    // force csr_imm_sel/zimm to whatever value the test needs.
    rand bit          csr_imm_sel;
    rand bit [4:0]    zimm;

    constraint c_default_imm_sel {
        soft csr_imm_sel == 1'b0;
        soft zimm         == 5'b0;
    }

    // valid CSR addresses, weighted per Section 5.4 (TC24) round-robin
    //
    // NOTE: marked `soft` -- TC38 (vseq_tc38_corner_unimplemented_csr)
    // deliberately writes to csr_addr=12'h001, an address OUTSIDE this
    // set, to exercise A13 (unimplemented CSR reads zero). A hard
    // constraint here makes that address unreachable and the inline
    // `with { csr_addr == addr; }` override in do_write() fails to
    // solve (Error-[CNST-CIF]). `soft` lets the inline override win for
    // TC38 while still applying this restriction for every other test
    // that doesn't override it.
    constraint c_valid_addr {
        soft csr_addr inside {
            12'h300, 12'h304, 12'h305, 12'h340,
            12'h341, 12'h342, 12'h343, 12'h344
        };
    }

    // funct3[1:0]: 50% WRITE(01) / 25% SET(10) / 25% CLEAR(11)
    //
    // NOTE: marked `soft` -- TC40 (vseq_tc40_illegal_funct3_default)
    // deliberately drives funct3[1:0]==2'b00 (the reserved/no-op
    // encoding) to exercise the DUT's default-case handling. The dist
    // above only enumerates 01/10/11, so as a hard constraint it makes
    // 2'b00 unreachable and the inline `with { funct3[1:0] == op; }`
    // override fails to solve. `soft` fixes the same way as above.
    constraint c_op_weight {
        soft funct3[1:0] dist { 2'b01 := 50, 2'b10 := 25, 2'b11 := 25 };
    }

    `uvm_object_utils_begin(csr_decode_seq_item)
        `uvm_field_int(csr_enable,   UVM_ALL_ON)
        `uvm_field_int(csr_addr,     UVM_ALL_ON)
        `uvm_field_int(funct3,       UVM_ALL_ON)
        `uvm_field_int(mret,         UVM_ALL_ON)
        `uvm_field_int(rd_1,         UVM_ALL_ON)
        `uvm_field_int(csr_imm_sel,  UVM_ALL_ON)
        `uvm_field_int(zimm,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "csr_decode_seq_item");
        super.new(name);
    endfunction

endclass : csr_decode_seq_item


// -----------------------------------------------------------------------
// Agent 2 : TrapHandler interface
// -----------------------------------------------------------------------
class csr_trap_seq_item extends uvm_sequence_item;

    rand bit        exception_taken;
    rand bit [3:0]  exception_code;
    rand bit        interrupt_taken;
    rand bit [3:0]  interrupt_code;
    rand bit [31:0] pc_location;
    rand bit [31:0] mtval_data;

    // TC25 CRand_Trap_Heavy default weighting; overridden by sequences
    //
    // NOTE: marked `soft` -- TC39 (vseq_tc39_illegal_simult_excp_interrupt)
    // deliberately forces exception_taken==1 AND interrupt_taken==1
    // (2'b11) simultaneously, to exercise the illegal/error-input case.
    // The dist above only enumerates 2'b10/01/00, so as a hard
    // constraint 2'b11 is unreachable and TC39's inline `with {}`
    // override fails to solve. `soft` fixes the same way as above.
    constraint c_trap_heavy {
        soft {exception_taken, interrupt_taken} dist {
            2'b10 := 40, // exception only
            2'b01 := 40, // interrupt only
            2'b00 := 20  // neither
        };
    }

    `uvm_object_utils_begin(csr_trap_seq_item)
        `uvm_field_int(exception_taken, UVM_ALL_ON)
        `uvm_field_int(exception_code,  UVM_ALL_ON)
        `uvm_field_int(interrupt_taken, UVM_ALL_ON)
        `uvm_field_int(interrupt_code,  UVM_ALL_ON)
        `uvm_field_int(pc_location,     UVM_ALL_ON)
        `uvm_field_int(mtval_data,      UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "csr_trap_seq_item");
        super.new(name);
    endfunction

endclass : csr_trap_seq_item


// -----------------------------------------------------------------------
// Agent 3 : IRQ fabric interface (asynchronous to clk)
// -----------------------------------------------------------------------
class csr_irq_seq_item extends uvm_sequence_item;

    rand bit irq_software;
    rand bit irq_timer;
    rand bit irq_external;

    // TC26 flapping: allow every combination, incl. all 8 patterns (CG4)
    constraint c_all_combos { 1; }

    `uvm_object_utils_begin(csr_irq_seq_item)
        `uvm_field_int(irq_software, UVM_ALL_ON)
        `uvm_field_int(irq_timer,    UVM_ALL_ON)
        `uvm_field_int(irq_external, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "csr_irq_seq_item");
        super.new(name);
    endfunction

endclass : csr_irq_seq_item


// -----------------------------------------------------------------------
// Monitor transaction: full cycle snapshot (inputs + outputs) broadcast
// to the scoreboard and coverage collector (Section 3.3).
// -----------------------------------------------------------------------
class csr_mon_txn extends uvm_sequence_item;

    // inputs
    bit          rst_n;
    bit          irq_software, irq_timer, irq_external;
    bit          csr_enable;
    bit [11:0]   csr_addr;
    bit [2:0]    funct3;
    bit          mret;
    bit [31:0]   csr_wdata_in;
    bit          exception_taken;
    bit [3:0]    exception_code;
    bit          interrupt_taken;
    bit [3:0]    interrupt_code;
    bit [31:0]   pc_location;
    bit [31:0]   mtval_data;

    // outputs
    bit [31:0]   mie_bits;
    bit          global_mie;
    bit [31:0]   csr_rdata;
    bit [31:0]   mret_pc;
    bit [31:0]   trap_pc;

    `uvm_object_utils_begin(csr_mon_txn)
        `uvm_field_int(rst_n,           UVM_ALL_ON)
        `uvm_field_int(irq_software,    UVM_ALL_ON)
        `uvm_field_int(irq_timer,       UVM_ALL_ON)
        `uvm_field_int(irq_external,    UVM_ALL_ON)
        `uvm_field_int(csr_enable,      UVM_ALL_ON)
        `uvm_field_int(csr_addr,        UVM_ALL_ON)
        `uvm_field_int(funct3,          UVM_ALL_ON)
        `uvm_field_int(mret,            UVM_ALL_ON)
        `uvm_field_int(csr_wdata_in,    UVM_ALL_ON)
        `uvm_field_int(exception_taken, UVM_ALL_ON)
        `uvm_field_int(exception_code,  UVM_ALL_ON)
        `uvm_field_int(interrupt_taken, UVM_ALL_ON)
        `uvm_field_int(interrupt_code,  UVM_ALL_ON)
        `uvm_field_int(pc_location,     UVM_ALL_ON)
        `uvm_field_int(mtval_data,      UVM_ALL_ON)
        `uvm_field_int(mie_bits,        UVM_ALL_ON)
        `uvm_field_int(global_mie,      UVM_ALL_ON)
        `uvm_field_int(csr_rdata,       UVM_ALL_ON)
        `uvm_field_int(mret_pc,         UVM_ALL_ON)
        `uvm_field_int(trap_pc,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "csr_mon_txn");
        super.new(name);
    endfunction

endclass : csr_mon_txn
