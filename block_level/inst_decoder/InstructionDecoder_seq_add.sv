// ===================== ADDED SEQUENCES =====================

class InstructionDecoder_dir_seq extends uvm_sequence #(InstructionDecoder_seq_item);
    `uvm_object_utils(InstructionDecoder_dir_seq)
    int unsigned n_sent;
    function new(string name = "InstructionDecoder_dir_seq");
        super.new(name);
    endfunction
    task send(bit [31:0] inst);
        InstructionDecoder_seq_item tx;
        tx = InstructionDecoder_seq_item::type_id::create("tx");
        start_item(tx);
        tx.inst_out = inst;
        finish_item(tx);
        n_sent++;
    endtask
    task post_body();
        `uvm_info("SEQ_CNT", $sformatf("%s: %0d items", get_type_name(), n_sent), UVM_LOW)
    endtask
endclass

// 1. one 1 walked over inst[31:7], for each of the 11 legal opcodes (275 items)
class InstructionDecoder_walk1_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_walk1_seq)
    function new(string name = "InstructionDecoder_walk1_seq"); super.new(name); endfunction
    task body();
        bit [6:0] ops[11] = '{`OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR, `OPCODE_STYPE,
                              `OPCODE_BTYPE, `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL, `OPCODE_SYSTEM, `OPCODE_FENCE};
        foreach (ops[o])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = 32'h1 << i;
                send({v[31:7], ops[o]});
            end
    endtask
endclass

// 2. one 0 walked over an all-ones inst[31:7], 11 opcodes (275 items)
class InstructionDecoder_walk0_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_walk0_seq)
    function new(string name = "InstructionDecoder_walk0_seq"); super.new(name); endfunction
    task body();
        bit [6:0] ops[11] = '{`OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR, `OPCODE_STYPE,
                              `OPCODE_BTYPE, `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL, `OPCODE_SYSTEM, `OPCODE_FENCE};
        foreach (ops[o])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = ~(32'h1 << i);
                send({v[31:7], ops[o]});
            end
    endtask
endclass

// 3. every register number 0..31 in the rd, rs1 and rs2 fields, 11 opcodes (1056 items)
class InstructionDecoder_regsweep_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_regsweep_seq)
    function new(string name = "InstructionDecoder_regsweep_seq"); super.new(name); endfunction
    task body();
        bit [6:0] ops[11] = '{`OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR, `OPCODE_STYPE,
                              `OPCODE_BTYPE, `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL, `OPCODE_SYSTEM, `OPCODE_FENCE};
        foreach (ops[o])
            for (int k = 0; k < 32; k++) begin
                bit [4:0] r = k;
                send({12'b0, 5'd0, 3'b0, r, ops[o]});          // rd
                send({12'b0, r, 3'b0, 5'd0, ops[o]});          // rs1
                send({7'b0, r, 5'd0, 3'b0, 5'd0, ops[o]});     // rs2
            end
    endtask
endclass

// 4. funct3 x funct7 on R/I-type, funct3 x immediate patterns on the other opcodes (368 items)
class InstructionDecoder_funct_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_funct_seq)
    function new(string name = "InstructionDecoder_funct_seq"); super.new(name); endfunction
    task body();
        bit [6:0]  f7s[11] = '{7'h01, 7'h02, 7'h04, 7'h08, 7'h10, 7'h20, 7'h40, 7'h00, 7'h7F, 7'h55, 7'h2A};
        bit [6:0]  ops6[6] = '{`OPCODE_LTYPE, `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JALR, `OPCODE_FENCE, `OPCODE_SYSTEM};
        bit [24:0] pats[4] = '{25'h0000000, 25'h1FFFFFF, 25'h0AAAAAA, 25'h1555555};
        foreach (f7s[i])
            for (int k = 0; k < 8; k++) begin
                bit [2:0] f = k;
                send({f7s[i], 5'd3, 5'd2, f, 5'd1, `OPCODE_RTYPE});
                send({f7s[i], 5'd3, 5'd2, f, 5'd1, `OPCODE_ITYPE});
            end
        foreach (ops6[o])
            for (int k = 0; k < 8; k++)
                foreach (pats[p]) begin
                    bit [31:0] v = {pats[p], 7'b0};
                    v[14:12] = k;
                    v[6:0]   = ops6[o];
                    send(v);
                end
    endtask
endclass

// 5. SYSTEM: funct3 0..7 x 10 csr/priv codes x rs1 {0,1,31} x rd {0,31} (480 items)
class InstructionDecoder_syscsr_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_syscsr_seq)
    function new(string name = "InstructionDecoder_syscsr_seq"); super.new(name); endfunction
    task body();
        bit [11:0] csrs[10] = '{12'h000, 12'h001, 12'h302, 12'h300, 12'h305, 12'h341, 12'hFFF, 12'h002, 12'h102, 12'h7B2};
        bit [4:0]  r1s[3]   = '{5'd0, 5'd1, 5'd31};
        bit [4:0]  rds[2]   = '{5'd0, 5'd31};
        for (int k = 0; k < 8; k++) begin
            bit [2:0] f = k;
            foreach (csrs[c])
                foreach (r1s[a])
                    foreach (rds[d])
                        send({csrs[c], r1s[a], f, rds[d], `OPCODE_SYSTEM});
        end
    endtask
endclass

// 6. all 128 values of inst[6:0] x 4 upper patterns (512 items)
class InstructionDecoder_opsweep_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_opsweep_seq)
    function new(string name = "InstructionDecoder_opsweep_seq"); super.new(name); endfunction
    task body();
        bit [24:0] pats[4] = '{25'h0000000, 25'h1FFFFFF, 25'h0AAAAAA, 25'h1555555};
        for (int op = 0; op < 128; op++)
            foreach (pats[p]) begin
                bit [6:0] o = op;
                send({pats[p], o});
            end
    endtask
endclass

// 7. one real RV32IM + Zicsr + FENCE encoding for each mnemonic (56 items)
class InstructionDecoder_isa_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_isa_seq)
    function new(string name = "InstructionDecoder_isa_seq"); super.new(name); endfunction
    task body();
        bit [2:0] i_alu[6] = '{3'b000, 3'b010, 3'b011, 3'b100, 3'b110, 3'b111};
        bit [2:0] lds[5]   = '{3'b000, 3'b001, 3'b010, 3'b100, 3'b101};
        bit [2:0] sts[3]   = '{3'b000, 3'b001, 3'b010};
        bit [2:0] brs[6]   = '{3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111};
        // R-type: ADD..AND (f7=00), SUB/SRA (f7=20), MUL..REMU (f7=01)
        for (int k = 0; k < 8; k++) begin
            bit [2:0] f = k;
            send({7'h00, 5'd6, 5'd5, f, 5'd7, `OPCODE_RTYPE});
        end
        send({7'h20, 5'd6, 5'd5, 3'b000, 5'd7, `OPCODE_RTYPE});   // SUB
        send({7'h20, 5'd6, 5'd5, 3'b101, 5'd7, `OPCODE_RTYPE});   // SRA
        for (int k = 0; k < 8; k++) begin
            bit [2:0] f = k;
            send({7'h01, 5'd6, 5'd5, f, 5'd7, `OPCODE_RTYPE});    // M extension
        end
        // I-type ALU
        foreach (i_alu[k]) send({12'hABC, 5'd5, i_alu[k], 5'd7, `OPCODE_ITYPE});
        send({7'h00, 5'd3, 5'd5, 3'b001, 5'd7, `OPCODE_ITYPE});   // SLLI
        send({7'h00, 5'd3, 5'd5, 3'b101, 5'd7, `OPCODE_ITYPE});   // SRLI
        send({7'h20, 5'd3, 5'd5, 3'b101, 5'd7, `OPCODE_ITYPE});   // SRAI
        // loads, stores, branches
        foreach (lds[k]) send({12'hABC, 5'd5, lds[k], 5'd7, `OPCODE_LTYPE});
        foreach (sts[k]) send({7'h55, 5'd6, 5'd5, sts[k], 5'h0A, `OPCODE_STYPE});
        foreach (brs[k]) send({1'b1, 6'h2A, 5'd6, 5'd5, brs[k], 4'hB, 1'b1, `OPCODE_BTYPE});
        // jumps and upper immediates
        send({1'b1, 10'h2AA, 1'b1, 8'hF0, 5'd1, `OPCODE_JAL});
        send({12'hABC, 5'd5, 3'b000, 5'd1, `OPCODE_JALR});
        send({20'hABCDE, 5'd7, `OPCODE_LUI});
        send({20'h12345, 5'd7, `OPCODE_AUIPC});
        // SYSTEM
        send({12'h000, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM});      // ECALL
        send({12'h001, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM});      // EBREAK
        send({12'h302, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM});      // MRET
        send({12'h300, 5'd5, 3'b001, 5'd7, `OPCODE_SYSTEM});      // CSRRW
        send({12'h300, 5'd5, 3'b010, 5'd7, `OPCODE_SYSTEM});      // CSRRS
        send({12'h300, 5'd5, 3'b011, 5'd7, `OPCODE_SYSTEM});      // CSRRC
        send({12'h300, 5'd9, 3'b101, 5'd7, `OPCODE_SYSTEM});      // CSRRWI
        send({12'h300, 5'd9, 3'b110, 5'd7, `OPCODE_SYSTEM});      // CSRRSI
        send({12'h300, 5'd9, 3'b111, 5'd7, `OPCODE_SYSTEM});      // CSRRCI
        // FENCE, FENCE.I
        send({4'b0000, 4'b1111, 4'b1111, 5'd0, 3'b000, 5'd0, `OPCODE_FENCE});
        send({12'h000, 5'd0, 3'b001, 5'd0, `OPCODE_FENCE});
    endtask
endclass

// 8. 2000 fully random 32-bit words (opcode constraint off, so low bits are random too)
class InstructionDecoder_randfull_seq extends InstructionDecoder_dir_seq;
    `uvm_object_utils(InstructionDecoder_randfull_seq)
    function new(string name = "InstructionDecoder_randfull_seq"); super.new(name); endfunction
    task body();
        InstructionDecoder_seq_item tx;
        repeat (2000) begin
            tx = InstructionDecoder_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_opcode_dist.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("DEC_ADD_SEQ", "Randomization failed")
            finish_item(tx);
            n_sent++;
        end
    endtask
endclass
