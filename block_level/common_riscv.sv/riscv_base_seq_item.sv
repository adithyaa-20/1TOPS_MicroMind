`ifndef RISCV_BASE_SEQ_ITEM_SV
`define RISCV_BASE_SEQ_ITEM_SV

// ============================================================
// FILE    : riscv_base_seq_item.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base transaction class — shared by ALL 20 blocks
//           Every block extends this and adds its own fields
// ============================================================

class riscv_base_seq_item extends uvm_sequence_item;

    // ─────────────────────────────────────────────────────────
    // RESULT TRACKING — common to every block
    // ─────────────────────────────────────────────────────────
    bit [`DATA_WIDTH-1:0]   actual;       // DUT output
    bit [`DATA_WIDTH-1:0]   expected;     // golden model output
    bit                     pass;         // 1=match 0=mismatch
    int unsigned            trans_id;     // unique transaction ID
    string                  trans_type;   // "WRITE","READ","ALU" etc
    time                    timestamp;    // sim time of capture

    // ─────────────────────────────────────────────────────────
    // INSTRUCTION FIELDS — shared by DECODER,CONTROL,RF,EXTEND
    // ─────────────────────────────────────────────────────────
    rand bit [`INSTR_WIDTH-1:0]    instr;    // full 32-bit instruction
    rand bit [`OPC_WIDTH-1:0]      opcode;   // instr[6:0]
    rand bit [`REG_ADDR_WIDTH-1:0] rd;       // instr[11:7]
    rand bit [`F3_WIDTH-1:0]       funct3;   // instr[14:12]
    rand bit [`REG_ADDR_WIDTH-1:0] rs1;      // instr[19:15]
    rand bit [`REG_ADDR_WIDTH-1:0] rs2;      // instr[24:20]
    rand bit [`F7_WIDTH-1:0]       funct7;   // instr[31:25]

    // ─────────────────────────────────────────────────────────
    // PC FIELDS — shared by PC_REG,IF/ID,ID/EXE,BRANCH
    // ─────────────────────────────────────────────────────────
    rand bit [`ADDR_WIDTH-1:0]     pc;           // current PC
    rand bit [`ADDR_WIDTH-1:0]     pc_next;      // PC + 4
    rand bit [`ADDR_WIDTH-1:0]     pc_target;    // branch/jump target

    // ─────────────────────────────────────────────────────────
    // CONTROL SIGNALS — shared by CONTROL UNIT, HAZARD
    // ─────────────────────────────────────────────────────────
    bit                            reg_wr;       // register write enable
    bit                            mem_wr;       // memory write enable
    bit                            mem_rd;       // memory read enable
    bit [`RESULT_SRC_WIDTH-1:0]    result_src;   // result mux 000-110
    bit [`ALUOP_WIDTH-1:0]         alu_op;       // ALU operation
    bit                            alu_src;      // 0=reg 1=imm

    // ─────────────────────────────────────────────────────────
    // EXCEPTION FLAGS — shared by TRAP,CSR,DECODER,LSU
    // ─────────────────────────────────────────────────────────
    bit                            ecall;
    bit                            ebreak;
    bit                            mret;
    bit                            illegal_instr;
    bit                            instr_acc_fault;
    bit                            load_fault;
    bit                            store_fault;
    bit                            misalign_load;
    bit                            misalign_store;

    // ─────────────────────────────────────────────────────────
    // PIPELINE CONTROL — shared by HAZARD, ALL pipeline regs
    // ─────────────────────────────────────────────────────────
    bit                            pc_freeze;
    bit                            ifid_stall;
    bit                            ifid_flush;
    bit                            idexe_flush;
    bit                            stall_buffer;
    bit [`FWD_WIDTH-1:0]           fw_1;
    bit [`FWD_WIDTH-1:0]           fw_2;
    bit                            mu_busy;
    bit                            stall_d;

    // ─────────────────────────────────────────────────────────
    // UVM FACTORY + FIELD AUTOMATION
    // ─────────────────────────────────────────────────────────
    `uvm_object_utils_begin(riscv_base_seq_item)
        `uvm_field_int(actual,           UVM_ALL_ON)
        `uvm_field_int(expected,         UVM_ALL_ON)
        `uvm_field_int(pass,             UVM_ALL_ON)
        `uvm_field_int(trans_id,         UVM_ALL_ON)
        `uvm_field_string(trans_type,    UVM_ALL_ON)
        `uvm_field_int(instr,            UVM_ALL_ON)
        `uvm_field_int(opcode,           UVM_ALL_ON)
        `uvm_field_int(rd,               UVM_ALL_ON)
        `uvm_field_int(funct3,           UVM_ALL_ON)
        `uvm_field_int(rs1,              UVM_ALL_ON)
        `uvm_field_int(rs2,              UVM_ALL_ON)
        `uvm_field_int(funct7,           UVM_ALL_ON)
        `uvm_field_int(pc,               UVM_ALL_ON)
        `uvm_field_int(pc_next,          UVM_ALL_ON)
        `uvm_field_int(pc_target,        UVM_ALL_ON)
        `uvm_field_int(reg_wr,           UVM_ALL_ON)
        `uvm_field_int(mem_wr,           UVM_ALL_ON)
        `uvm_field_int(mem_rd,           UVM_ALL_ON)
        `uvm_field_int(result_src,       UVM_ALL_ON)
        `uvm_field_int(alu_op,           UVM_ALL_ON)
        `uvm_field_int(alu_src,          UVM_ALL_ON)
        `uvm_field_int(ecall,            UVM_ALL_ON)
        `uvm_field_int(ebreak,           UVM_ALL_ON)
        `uvm_field_int(mret,             UVM_ALL_ON)
        `uvm_field_int(illegal_instr,    UVM_ALL_ON)
        `uvm_field_int(instr_acc_fault,  UVM_ALL_ON)
        `uvm_field_int(load_fault,       UVM_ALL_ON)
        `uvm_field_int(store_fault,      UVM_ALL_ON)
        `uvm_field_int(misalign_load,    UVM_ALL_ON)
        `uvm_field_int(misalign_store,   UVM_ALL_ON)
        `uvm_field_int(pc_freeze,        UVM_ALL_ON)
        `uvm_field_int(ifid_stall,       UVM_ALL_ON)
        `uvm_field_int(ifid_flush,       UVM_ALL_ON)
        `uvm_field_int(idexe_flush,      UVM_ALL_ON)
        `uvm_field_int(stall_buffer,     UVM_ALL_ON)
        `uvm_field_int(fw_1,             UVM_ALL_ON)
        `uvm_field_int(fw_2,             UVM_ALL_ON)
        `uvm_field_int(mu_busy,          UVM_ALL_ON)
        `uvm_field_int(stall_d,          UVM_ALL_ON)
    `uvm_object_utils_end

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_seq_item");
        super.new(name);
        trans_id   = 0;
        trans_type = "UNDEFINED";
        pass       = 0;
        timestamp  = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONSTRAINTS
    // ─────────────────────────────────────────────────────────

    // PC must always be 4-byte aligned
    constraint pc_align_c {
        pc[1:0]        == 2'b00;
        pc_next[1:0]   == 2'b00;
        pc_target[1:0] == 2'b00;
    }

    // Valid register addresses
    constraint valid_reg_c {
        rs1 inside {[0:`REG_DEPTH-1]};
        rs2 inside {[0:`REG_DEPTH-1]};
        rd  inside {[0:`REG_DEPTH-1]};
    }

    // Valid opcode from RISC-V ISA
    constraint valid_opcode_c {
        opcode inside {
            `OPC_R_TYPE,  `OPC_I_ARITH, `OPC_LOAD,
            `OPC_STORE,   `OPC_BRANCH,  `OPC_JAL,
            `OPC_JALR,    `OPC_LUI,     `OPC_AUIPC,
            `OPC_SYSTEM,  `OPC_FENCE
        };
    }

    // Valid result_src encoding
    constraint valid_result_src_c {
        result_src inside {
            `RESULT_ALU,       `RESULT_MEM,
            `RESULT_PC_NEXT,   `RESULT_PC_TARGET,
            `RESULT_IMM_EX,    `RESULT_CSR_RDATA
        };
    }

    // ─────────────────────────────────────────────────────────
    // COMMON METHODS — inherited by ALL 20 blocks
    // ─────────────────────────────────────────────────────────

    // Extract individual fields from full 32-bit instruction
    function void extract_fields();
        opcode = instr[6:0];
        rd     = instr[11:7];
        funct3 = instr[14:12];
        rs1    = instr[19:15];
        rs2    = instr[24:20];
        funct7 = instr[31:25];
    endfunction

    // Calculate PC+4
    function void calc_pc_next();
        pc_next = pc + `PC_INCREMENT;
    endfunction

    // Is M-extension instruction?
    function bit is_m_ext();
        return (opcode == `OPC_R_TYPE &&
                funct7 == `F7_MEXT);
    endfunction

    // Is a branch instruction?
    function bit is_branch();
        return (opcode == `OPC_BRANCH);
    endfunction

    // Is a load instruction?
    function bit is_load();
        return (opcode == `OPC_LOAD);
    endfunction

    // Is a store instruction?
    function bit is_store();
        return (opcode == `OPC_STORE);
    endfunction

    // Is a CSR instruction?
    function bit is_csr();
        return (opcode == `OPC_SYSTEM &&
                funct3 != 3'b000);
    endfunction

    // Compare actual vs expected
    virtual function bit compare_result();
        pass = (actual == expected);
        return pass;
    endfunction

    // Record timestamp
    function void capture_time();
        timestamp = $time;
    endfunction

    // Common display method — override per block
    virtual function void display(string tag = "BASE");
        `uvm_info(tag, $sformatf(
            "\n==============================\
             \n TRANS_ID  : %0d\
             \n TRANS_TYPE: %s\
             \n TIME      : %0t\
             \n INSTR     : 0x%08h\
             \n OPCODE    : 0x%02h\
             \n RD/RS1/RS2: x%0d / x%0d / x%0d\
             \n FUNCT3    : 0x%01h\
             \n FUNCT7    : 0x%02h\
             \n PC        : 0x%08h\
             \n PC_NEXT   : 0x%08h\
             \n PC_TARGET : 0x%08h\
             \n ACTUAL    : 0x%08h\
             \n EXPECTED  : 0x%08h\
             \n RESULT    : %s\
             \n==============================",
            trans_id, trans_type, timestamp,
            instr, opcode,
            rd, rs1, rs2,
            funct3, funct7,
            pc, pc_next, pc_target,
            actual, expected,
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction

endclass

`endif // RISCV_BASE_SEQ_ITEM_SV
