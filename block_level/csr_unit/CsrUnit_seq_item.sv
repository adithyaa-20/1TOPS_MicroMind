// =============================================================================
// CsrUnit_seq_item.sv
// UVM sequence items -- one per agent -- plus the monitor's combined
// transaction used for scoreboard/coverage broadcast.
//
// RTL-sync changes:
//   * csr_decode_seq_item: new rand field instret_commit (soft 70/30 dist).
//   * c_valid_addr now also contains mcycle/mcycleh/minstret/minstreth.
//   * csr_mon_txn: now carries csr_imm_sel, zimm and instret_commit so the
//     scoreboard / coverage no longer have to infer them.
// =============================================================================

// -----------------------------------------------------------------------
// Agent 1 : decode-stage CSR instruction interface
// -----------------------------------------------------------------------
class csr_decode_seq_item extends uvm_sequence_item;

    rand bit          csr_enable;
    rand bit [11:0]   csr_addr;
    rand bit [2:0]    funct3;
    rand bit          mret;
    rand bit [31:0]   rd_1;
    rand bit          csr_imm_sel;
    rand bit [4:0]    zimm;
    rand bit          instret_commit;   // NEW: retire pulse (minstret)

    // rd_1 path by default; mux tests override explicitly
    constraint c_default_imm_sel {
        soft csr_imm_sel == 1'b0;
        soft zimm         == 5'b0;
    }

    // retire pulse: mostly 1 so minstret moves, sometimes 0 (bubble/stall)
    constraint c_default_instret {
        soft instret_commit dist { 1'b1 := 70, 1'b0 := 30 };
    }

    // valid CSR addresses (soft: TC38/TC47 deliberately go outside the set)
    constraint c_valid_addr {
        soft csr_addr inside {
            12'h300, 12'h304, 12'h305, 12'h340,
            12'h341, 12'h342, 12'h343, 12'h344,
            12'hB00, 12'hB80, 12'hB02, 12'hB82   // mcycle/h, minstret/h
        };
    }

    // funct3[1:0]: 50% WRITE / 25% SET / 25% CLEAR (soft: TC40 uses 2'b00)
    constraint c_op_weight {
        soft funct3[1:0] dist { 2'b01 := 50, 2'b10 := 25, 2'b11 := 25 };
    }

    `uvm_object_utils_begin(csr_decode_seq_item)
        `uvm_field_int(csr_enable,     UVM_ALL_ON)
        `uvm_field_int(csr_addr,       UVM_ALL_ON)
        `uvm_field_int(funct3,         UVM_ALL_ON)
        `uvm_field_int(mret,           UVM_ALL_ON)
        `uvm_field_int(rd_1,           UVM_ALL_ON)
        `uvm_field_int(csr_imm_sel,    UVM_ALL_ON)
        `uvm_field_int(zimm,           UVM_ALL_ON)
        `uvm_field_int(instret_commit, UVM_ALL_ON)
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

    // soft: TC39 forces both taken (2'b11)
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
// Monitor transaction: full cycle snapshot (inputs + outputs)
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
    bit          csr_imm_sel;        // NEW
    bit [4:0]    zimm;               // NEW
    bit          instret_commit;     // NEW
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
        `uvm_field_int(csr_imm_sel,     UVM_ALL_ON)
        `uvm_field_int(zimm,            UVM_ALL_ON)
        `uvm_field_int(instret_commit,  UVM_ALL_ON)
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
