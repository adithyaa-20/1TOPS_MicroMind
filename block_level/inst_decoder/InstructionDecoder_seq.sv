`ifndef INSTRUCTIONDECODER_SEQ_SV
`define INSTRUCTIONDECODER_SEQ_SV

`include "header.vh"

//------------------------------------------------------------------
// Reset / baseline sequence
//------------------------------------------------------------------
class InstructionDecoder_reset_seq extends uvm_sequence #(InstructionDecoder_seq_item);

    `uvm_object_utils(InstructionDecoder_reset_seq)

    function new(string name = "InstructionDecoder_reset_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item req;
        req = InstructionDecoder_seq_item::type_id::create("req");
        start_item(req);
        req.inst_out = 32'h0000_0000;
        finish_item(req);
    endtask

endclass

//------------------------------------------------------------------
// Directed sequence - exercises every instruction category and the
// known corner cases (illegal fn3 on JALR/SYSTEM, ALT funct7, sign
// extension boundaries, ecall/ebreak/mret, csr reg vs imm variants,
// zimm zero/nonzero, unrecognized opcode).
//------------------------------------------------------------------
class InstructionDecoder_directed_seq extends uvm_sequence #(InstructionDecoder_seq_item);

    `uvm_object_utils(InstructionDecoder_directed_seq)

    function new(string name = "InstructionDecoder_directed_seq");
        super.new(name);
    endfunction

    task send(InstructionDecoder_seq_item req);
        start_item(req);
        finish_item(req);
    endtask

    task body();
        InstructionDecoder_seq_item req;

        // R-type, normal funct7
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_rtype(5'd1, 5'd2, 5'd3, 3'b000, `FUNCT7_NORMAL);
        send(req);

        // R-type, ALT funct7 (SUB/SRA style)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_rtype(5'd4, 5'd5, 5'd6, 3'b000, `FUNCT7_ALT);
        send(req);

        // R-type, funct7 value outside NORMAL/ALT (fn_7 passes through
        // unconditionally in this decoder - hits cp_fn7_rtype "others")
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_rtype(5'd4, 5'd5, 5'd6, 3'b000, 7'h55);
        send(req);

        // R-type, full fn3 sweep 0..7 (cp_fn3_rtype)
        for (int f3 = 0; f3 <= 7; f3++) begin
            req = InstructionDecoder_seq_item::type_id::create("req");
            req.build_rtype(5'd1, 5'd2, 5'd3, f3[2:0], `FUNCT7_NORMAL);
            send(req);
        end

        // I-type ALU, positive immediate (MSB=0)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_itype_alu(5'd1, 5'd2, 3'b000, 12'h3FF);
        send(req);

        // I-type ALU, negative immediate (MSB=1, sign extension)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_itype_alu(5'd1, 5'd2, 3'b000, 12'hFFF);
        send(req);

        // Load, positive and negative immediate
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_load(5'd7, 5'd8, 3'b010, 12'h001);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_load(5'd7, 5'd8, 3'b010, 12'hFFE);
        send(req);

        // JALR legal (fn3 == 0), positive immediate
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_jalr(5'd9, 5'd10, 3'b000, 12'h010);
        send(req);

        // JALR legal (fn3 == 0), negative immediate (cp_imm_sign neg
        // bin under the JALR gate, which only samples on the legal path)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_jalr(5'd9, 5'd10, 3'b000, 12'hFFE);
        send(req);

        // JALR illegal fn3 (sweep 1..7)
        for (int f3 = 1; f3 <= 7; f3++) begin
            req = InstructionDecoder_seq_item::type_id::create("req");
            req.build_jalr(5'd9, 5'd10, f3[2:0], 12'h010);
            send(req);
        end

        // Store, positive and negative immediate
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_store(5'd11, 5'd12, 3'b010, 12'h001);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_store(5'd11, 5'd12, 3'b010, 12'hFFE);
        send(req);

        // Branch, taken-direction (negative) and positive offset
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_branch(5'd13, 5'd14, 3'b000, 13'h0FFE);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_branch(5'd13, 5'd14, 3'b000, 13'h1FFE);
        send(req);

        // LUI / AUIPC
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_lui(5'd15, 20'hABCDE);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_auipc(5'd16, 20'h12345);
        send(req);

        // JAL, positive and negative offset
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_jal(5'd17, 21'h001FFE);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_jal(5'd17, 21'h1FFFFE);
        send(req);

        // SYSTEM privileged: ECALL, EBREAK, MRET
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_system_privileged(12'h000); // ecall
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_system_privileged(12'h001); // ebreak
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_system_privileged(12'h302); // mret
        send(req);

        // SYSTEM privileged: fn3==0 but not a recognized CSR encoding
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_system_privileged(12'h010);
        send(req);

        // SYSTEM, fn3==4 (not decoded by any branch -> illegal_inst,
        // op_code stays default; cp_fn3_system.illegal_fn3 bin)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.inst_out = {12'h305, 5'd1, 3'd4, 5'd2, `OPCODE_SYSTEM};
        send(req);

        // SYSTEM, fn3==4 (not decoded by any branch -> illegal_inst,
        // op_code stays default; cp_fn3_system.illegal_fn3 bin)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.inst_out = {12'h305, 5'd1, 3'd4, 5'd2, `OPCODE_SYSTEM};
        send(req);

        // CSR register variants (CSRRW, CSRRS, CSRRC)
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrr(5'd18, 5'd19, `FUNCT3_1, 12'h305);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrr(5'd18, 5'd19, `FUNCT3_2, 12'h305);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrr(5'd18, 5'd19, `FUNCT3_3, 12'h305);
        send(req);

        // CSR immediate variants (CSRRWI, CSRRSI, CSRRCI) - zimm zero and nonzero
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrri(5'd0, 5'd19, `FUNCT3_5, 12'h305);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrri(5'd1, 5'd19, `FUNCT3_5, 12'h305);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrri(5'd7, 5'd19, `FUNCT3_6, 12'h305);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_csrri(5'd31, 5'd19, `FUNCT3_7, 12'h305);
        send(req);

        // Unrecognized opcode -> illegal_inst
        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_illegal_opcode(7'h7F);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_illegal_opcode(7'h55);
        send(req);

        req = InstructionDecoder_seq_item::type_id::create("req");
        req.build_illegal_opcode(7'h00);
        send(req);
    endtask

endclass

//------------------------------------------------------------------
// Random sequence layered on top of directed for coverage fill
//------------------------------------------------------------------
class InstructionDecoder_random_seq extends uvm_sequence #(InstructionDecoder_seq_item);

    `uvm_object_utils(InstructionDecoder_random_seq)

    rand int unsigned num_txns = 200;

    function new(string name = "InstructionDecoder_random_seq");
        super.new(name);
    endfunction

    task body();
        InstructionDecoder_seq_item req;
        repeat (num_txns) begin
            req = InstructionDecoder_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_error("RAND_FAIL", "Randomization failed for InstructionDecoder_seq_item")
            finish_item(req);
        end
    endtask

endclass

`endif
