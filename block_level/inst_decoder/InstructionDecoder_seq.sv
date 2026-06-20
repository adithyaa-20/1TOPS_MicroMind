`ifndef INSTRUCTIONDECODER_SEQ_SV
`define INSTRUCTIONDECODER_SEQ_SV

`include "header.vh"

//=============================================================================
// Helper macro — must be defined before first use
//=============================================================================
`define SEND_FIXED_INST(VAL) \
    begin \
        InstructionDecoder_seq_item txn_f; \
        txn_f = InstructionDecoder_seq_item::type_id::create("txn_f"); \
        start_item(txn_f); \
        txn_f.inst_out = VAL; \
        finish_item(txn_f); \
    end

//=============================================================================
// Base sequence
//=============================================================================
class InstructionDecoder_base_seq extends uvm_sequence #(InstructionDecoder_seq_item);
    `uvm_object_utils(InstructionDecoder_base_seq)
    function new(string name = "InstructionDecoder_base_seq");
        super.new(name);
    endfunction
endclass

//=============================================================================
// 1. Random sequence (fully unconstrained)
//=============================================================================
class InstructionDecoder_rand_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_rand_seq)
    int unsigned num_txns = 500;

    function new(string name = "InstructionDecoder_rand_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        repeat (num_txns) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize())
                `uvm_fatal("RAND_SEQ", "Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 2. R-type directed sequence
//=============================================================================
class InstructionDecoder_rtype_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_rtype_seq)
    function new(string name = "InstructionDecoder_rtype_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        // ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
        // MUL, MULH, DIV, REM variants
        logic [6:0] fn7_vals[2] = '{`FUNCT7_NORMAL, 7'b0000001};
        logic [2:0] fn3_vals[8] = '{3'b000,3'b001,3'b010,3'b011,
                                     3'b100,3'b101,3'b110,3'b111};
        foreach (fn7_vals[i]) begin
            foreach (fn3_vals[j]) begin
                txn = InstructionDecoder_seq_item::type_id::create("txn");
                start_item(txn);
                if (!txn.randomize() with {
                    inst_out[6:0]   == `OPCODE_RTYPE;
                    inst_out[31:25] == fn7_vals[i];
                    inst_out[14:12] == fn3_vals[j];
                }) `uvm_fatal("RTYPE_SEQ","Randomization failed")
                finish_item(txn);
            end
        end
        // SUB / SRA (fn7=0100000)
        foreach (fn3_vals[j]) begin
            if (fn3_vals[j] inside {3'b000, 3'b101}) begin
                txn = InstructionDecoder_seq_item::type_id::create("txn");
                start_item(txn);
                if (!txn.randomize() with {
                    inst_out[6:0]   == `OPCODE_RTYPE;
                    inst_out[31:25] == 7'b0100000;
                    inst_out[14:12] == fn3_vals[j];
                }) `uvm_fatal("RTYPE_SEQ","Randomization failed")
                finish_item(txn);
            end
        end
    endtask
endclass

//=============================================================================
// 3. I-type ALU directed sequence (all fn3)
//=============================================================================
class InstructionDecoder_itype_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_itype_seq)
    function new(string name = "InstructionDecoder_itype_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        logic [2:0] fn3_vals[8] = '{3'b000,3'b001,3'b010,3'b011,
                                     3'b100,3'b101,3'b110,3'b111};
        foreach (fn3_vals[i]) begin
            // positive imm
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_ITYPE;
                inst_out[14:12] == fn3_vals[i];
                inst_out[31]    == 1'b0;   // positive imm
            }) `uvm_fatal("ITYPE_SEQ","Randomization failed")
            finish_item(txn);
            // negative imm
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_ITYPE;
                inst_out[14:12] == fn3_vals[i];
                inst_out[31]    == 1'b1;   // negative imm
            }) `uvm_fatal("ITYPE_SEQ","Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 4. Load directed sequence (all fn3)
//=============================================================================
class InstructionDecoder_load_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_load_seq)
    function new(string name = "InstructionDecoder_load_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        logic [2:0] fn3_vals[5] = '{3'b000,3'b001,3'b010,3'b100,3'b101};
        foreach (fn3_vals[i]) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_LTYPE;
                inst_out[14:12] == fn3_vals[i];
            }) `uvm_fatal("LOAD_SEQ","Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 5. Store directed sequence (SW/SH/SB)
//=============================================================================
class InstructionDecoder_store_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_store_seq)
    function new(string name = "InstructionDecoder_store_seq");
        super.new(name);
    endfunction

    // helper array to iterate over sign bits {0, 1}
    protected int sign[2] = '{0, 1};

    task body();
        InstructionDecoder_seq_item txn;
        logic [2:0] fn3_vals[3] = '{3'b000, 3'b001, 3'b010};
        foreach (fn3_vals[i]) begin
            // positive and negative immediate offsets
            foreach (sign[s]) begin
                txn = InstructionDecoder_seq_item::type_id::create("txn");
                start_item(txn);
                if (!txn.randomize() with {
                    inst_out[6:0]   == `OPCODE_STYPE;
                    inst_out[14:12] == fn3_vals[i];
                    inst_out[31]    == sign[s][0];
                }) `uvm_fatal("STORE_SEQ","Randomization failed")
                finish_item(txn);
            end
        end
    endtask
endclass

//=============================================================================
// 6. Branch directed sequence (all BEQ/BNE/BLT/BGE/BLTU/BGEU)
//=============================================================================
class InstructionDecoder_branch_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_branch_seq)
    function new(string name = "InstructionDecoder_branch_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        logic [2:0] fn3_vals[6] = '{3'b000,3'b001,3'b100,3'b101,3'b110,3'b111};
        foreach (fn3_vals[i]) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_BTYPE;
                inst_out[14:12] == fn3_vals[i];
                inst_out[31]    == 1'b0;
            }) `uvm_fatal("BRANCH_SEQ","Randomization failed")
            finish_item(txn);
            // negative offset
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_BTYPE;
                inst_out[14:12] == fn3_vals[i];
                inst_out[31]    == 1'b1;
            }) `uvm_fatal("BRANCH_SEQ","Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 7. LUI / AUIPC sequence
//=============================================================================
class InstructionDecoder_upper_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_upper_seq)
    function new(string name = "InstructionDecoder_upper_seq");
        super.new(name);
    endfunction

    // helper array to iterate over rd=0 and rd!=0 cases
    protected bit rd_z[2] = '{1'b0, 1'b1};

    task body();
        InstructionDecoder_seq_item txn;
        logic [6:0] opcodes[2] = '{`OPCODE_LUI, `OPCODE_AUIPC};
        foreach (opcodes[i]) begin
            // rd=x0 and rd!=x0, imm sign variations
            foreach (rd_z[r]) begin
                txn = InstructionDecoder_seq_item::type_id::create("txn");
                start_item(txn);
                if (!txn.randomize() with {
                    inst_out[6:0]  == opcodes[i];
                    inst_out[11:7] inside {[1:31]} || rd_z[r];
                    if (rd_z[r]) inst_out[11:7] == 5'b0; else inst_out[11:7] != 5'b0;
                }) `uvm_fatal("UPPER_SEQ","Randomization failed")
                finish_item(txn);
            end
        end
    endtask
endclass

//=============================================================================
// 8. JAL directed sequence
//=============================================================================
class InstructionDecoder_jal_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_jal_seq)
    function new(string name = "InstructionDecoder_jal_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        // positive / negative offsets, rd=x0 and rd!=x0
        repeat (10) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0] == `OPCODE_JAL;
            }) `uvm_fatal("JAL_SEQ","Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 9. JALR directed sequence (legal fn3=000 + illegal fn3!=000)
//=============================================================================
class InstructionDecoder_jalr_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_jalr_seq)
    function new(string name = "InstructionDecoder_jalr_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        // Legal JALR
        repeat (10) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_JALR;
                inst_out[14:12] == `FUNCT3_0;
            }) `uvm_fatal("JALR_SEQ","Randomization failed")
            finish_item(txn);
        end
        // Illegal JALR (fn3 != 000) — all 7 variants
        for (int fn3 = 1; fn3 <= 7; fn3++) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_JALR;
                inst_out[14:12] == fn3[2:0];
            }) `uvm_fatal("JALR_SEQ","Randomization failed")
            finish_item(txn);
        end
    endtask
endclass

//=============================================================================
// 10. SYSTEM sequence (ECALL, EBREAK, MRET, CSR-reg, CSR-imm, unknown priv)
//=============================================================================
class InstructionDecoder_system_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_system_seq)
    function new(string name = "InstructionDecoder_system_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;

        // ECALL: inst = 32'h00000073
        `SEND_FIXED_INST(32'h00000073)   // ecall
        // EBREAK: inst = 32'h00100073
        `SEND_FIXED_INST(32'h00100073)   // ebreak
        // MRET: inst = 32'h30200073
        `SEND_FIXED_INST(32'h30200073)   // mret

        // Unknown privileged (fn3=000, funct12 not any of above)
        repeat (5) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_SYSTEM;
                inst_out[14:12] == 3'b000;
                inst_out[31:20] != 12'b000000000000;
                inst_out[31:20] != 12'b000000000001;
                inst_out[31:20] != 12'b001100000010;
            }) `uvm_fatal("SYS_SEQ","Randomization failed")
            finish_item(txn);
        end

        // CSR register variants (fn3 = 001/010/011)
        for (int fn3 = 1; fn3 <= 3; fn3++) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_SYSTEM;
                inst_out[14:12] == fn3[2:0];
                inst_out[14]    == 1'b0;   // reg variant
            }) `uvm_fatal("SYS_SEQ","Randomization failed")
            finish_item(txn);
        end

        // CSR immediate variants (fn3 = 101/110/111)
        for (int fn3 = 5; fn3 <= 7; fn3++) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                inst_out[6:0]   == `OPCODE_SYSTEM;
                inst_out[14:12] == fn3[2:0];
                inst_out[14]    == 1'b1;   // imm variant
            }) `uvm_fatal("SYS_SEQ","Randomization failed")
            finish_item(txn);
        end

        // Cross-coverage closure: SYSTEM opcode with inst_out[31]=1 (imm sign 'neg')
        txn = InstructionDecoder_seq_item::type_id::create("txn");
        start_item(txn);
        if (!txn.randomize() with {
            inst_out[6:0]   == `OPCODE_SYSTEM;
            inst_out[14:12] == 3'b001;
            inst_out[31]    == 1'b1;
        }) `uvm_fatal("SYS_SEQ","Randomization failed")
        finish_item(txn);
    endtask
endclass

//=============================================================================
// 11. Unknown opcode → illegal_inst sequence
//=============================================================================
class InstructionDecoder_illegal_op_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_illegal_op_seq)
    function new(string name = "InstructionDecoder_illegal_op_seq");
        super.new(name);
    endfunction

    // Set of known-legal opcodes (to exclude)
    localparam logic [6:0] LEGAL_OPS[10] = '{
        `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_STYPE,
        `OPCODE_BTYPE, `OPCODE_LUI,   `OPCODE_AUIPC, `OPCODE_JAL,
        `OPCODE_JALR,  `OPCODE_SYSTEM
    };

    task body();
        InstructionDecoder_seq_item txn;
        repeat (30) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            if (!txn.randomize() with {
                !(inst_out[6:0] inside {`OPCODE_RTYPE, `OPCODE_ITYPE,
                                        `OPCODE_LTYPE, `OPCODE_STYPE,
                                        `OPCODE_BTYPE, `OPCODE_LUI,
                                        `OPCODE_AUIPC, `OPCODE_JAL,
                                        `OPCODE_JALR,  `OPCODE_SYSTEM});
            }) `uvm_fatal("ILL_SEQ","Randomization failed")
            finish_item(txn);
        end

        // Cross-coverage closure: OPCODE_DEFAULT with inst_out[31]=1 (imm sign 'neg')
        txn = InstructionDecoder_seq_item::type_id::create("txn");
        start_item(txn);
        if (!txn.randomize() with {
            inst_out[6:0] == `OPCODE_DEFAULT;
            inst_out[31]  == 1'b1;
        }) `uvm_fatal("ILL_SEQ","Randomization failed")
        finish_item(txn);
    endtask
endclass

//=============================================================================
// 12. Corner-case sequence (all-zeros, all-ones, alternating patterns)
//=============================================================================
class InstructionDecoder_corner_seq extends InstructionDecoder_base_seq;
    `uvm_object_utils(InstructionDecoder_corner_seq)
    function new(string name = "InstructionDecoder_corner_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item txn;
        logic [31:0] corner_vals[4] = '{
            32'h0000_0000,
            32'hFFFF_FFFF,
            32'hAAAA_AAAA,
            32'h5555_5555
        };
        foreach (corner_vals[i]) begin
            txn = InstructionDecoder_seq_item::type_id::create("txn");
            start_item(txn);
            txn.inst_out = corner_vals[i];
            finish_item(txn);
        end
    endtask
endclass

`endif // INSTRUCTIONDECODER_SEQ_SV
