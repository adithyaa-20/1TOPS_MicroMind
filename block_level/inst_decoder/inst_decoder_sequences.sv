`ifndef INST_DECODER_SEQUENCES_SV
`define INST_DECODER_SEQUENCES_SV
 
// ============================================================
// FILE    : inst_decoder_sequences.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : All stimulus sequences for inst_decoder
//           Implements all 32 test cases from verif plan:
//
//   inst_decoder_rand_seq      — TC15,TC16: fully random
//   inst_decoder_directed_seq  — TC01–TC14: all directed cases
//   inst_decoder_crv_seq       — TC17–TC20: constrained random
//   inst_decoder_corner_seq    — TC21–TC26: corner cases
//   inst_decoder_error_seq     — TC27–TC29: illegal/error
//   inst_decoder_stress_seq    — TC30–TC32: back-to-back stress
// ============================================================
 
// ============================================================
// HELPER TASK BASE — shared send_fixed helper
// ============================================================
class inst_decoder_base_seq extends riscv_base_sequence #(inst_decoder_seq_item);
 
    `uvm_object_utils(inst_decoder_base_seq)
 
    function new(string name = "inst_decoder_base_seq");
        super.new(name);
    endfunction
 
    // Send one transaction with fixed inst and stall values
    task send_fixed(bit [31:0] inst_val, bit stall_val);
        inst_decoder_seq_item tx;
        tx = inst_decoder_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
                instr    == inst_val;
                stall_id == stall_val;
            })
            `uvm_fatal("DEC_SEQ", "send_fixed randomize failed")
        finish_item(tx);
    endtask
 
    virtual task body();
        `uvm_fatal("DEC_BASE_SEQ", "body() must be overridden")
    endtask
 
endclass : inst_decoder_base_seq
 
 
// ============================================================
// RANDOM SEQUENCE — TC15, TC16
//   TC15: 10,000 random inst_out, stall=0
//   TC16: randomize stall_id each cycle + random inst_out
// ============================================================
class inst_decoder_rand_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_rand_seq)
 
    int unsigned num_txns;
 
    function new(string name = "inst_decoder_rand_seq");
        super.new(name);
        num_txns = 10000;
    endfunction
 
    virtual task body();
        inst_decoder_seq_item tx;
        // TC15 — stall=0, pure random instructions
        repeat (num_txns / 2) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with { stall_id == 1'b0; })
                `uvm_fatal("DEC_RAND_SEQ", "TC15 randomize failed")
            finish_item(tx);
        end
        `uvm_info("DEC_RAND_SEQ", "TC15 done — random stall=0", UVM_LOW)
 
        // TC16 — random stall_id + random instructions
        repeat (num_txns / 2) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize())
                `uvm_fatal("DEC_RAND_SEQ", "TC16 randomize failed")
            finish_item(tx);
        end
        `uvm_info("DEC_RAND_SEQ", "TC16 done — random stall+inst", UVM_LOW)
    endtask
 
endclass : inst_decoder_rand_seq
 
 
// ============================================================
// DIRECTED SEQUENCE — TC01–TC14
//   Every test case from verif plan section 4.1 and 4.2
// ============================================================
class inst_decoder_directed_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_directed_seq)
 
    function new(string name = "inst_decoder_directed_seq");
        super.new(name);
    endfunction
 
    virtual task body();
        // ── TC01: R-Type Sanity ───────────────────────────────
        // ADD x6, x5, x10  → 0x00A28333
        // op=0x33 fn3=0 fn7=0 rs1=5 rs2=10 rd=6 imm=0
        send_fixed(32'h00A28333, 1'b0);
        `uvm_info("DEC_DIR", "TC01: R-Type ADD x6,x5,x10", UVM_LOW)
 
        // ── TC02: I-Type ALU ──────────────────────────────────
        // ADDI x1, x2, 100  → 0x06410093
        // op=0x13 fn3=0 rs1=2 rd=1 imm=100
        send_fixed(32'h06410093, 1'b0);
        `uvm_info("DEC_DIR", "TC02: I-Type ADDI x1,x2,100", UVM_LOW)
 
        // ── TC03: I-Type Load ─────────────────────────────────
        // LW x3, 8(x4)  → 0x00822183
        // op=0x03 fn3=2 rs1=4 rd=3 imm=8
        send_fixed(32'h00822183, 1'b0);
        `uvm_info("DEC_DIR", "TC03: I-Type LW x3,8(x4)", UVM_LOW)
 
        // ── TC04: S-Type ──────────────────────────────────────
        // SW x5, 12(x6)  → 0x0053A623
        // op=0x23 fn3=2 rs1=6 rs2=5 imm=12
        send_fixed(32'h0053A623, 1'b0);
        `uvm_info("DEC_DIR", "TC04: S-Type SW x5,12(x6)", UVM_LOW)
 
        // ── TC05: B-Type ──────────────────────────────────────
        // BEQ x1, x2, +8  → 0x00208463
        // op=0x63 fn3=0 rs1=1 rs2=2 B-imm
        send_fixed(32'h00208463, 1'b0);
        `uvm_info("DEC_DIR", "TC05: B-Type BEQ x1,x2,+8", UVM_LOW)
 
        // ── TC06: U-Type LUI ──────────────────────────────────
        // LUI x10, 0xABCDE  → 0xABCDE537
        // op=0x37 rd=10 imm=0xABCDE
        send_fixed(32'hABCDE537, 1'b0);
        `uvm_info("DEC_DIR", "TC06: U-Type LUI x10,0xABCDE", UVM_LOW)
 
        // ── TC07: J-Type JAL ──────────────────────────────────
        // JAL x1, +16  → 0x010000EF
        // op=0x6F rd=1 J-imm correct
        send_fixed(32'h010000EF, 1'b0);
        `uvm_info("DEC_DIR", "TC07: J-Type JAL x1,+16", UVM_LOW)
 
        // ── TC08: ECALL ───────────────────────────────────────
        // 32'h00000073 — funct12=0 → ecall=1
        send_fixed(32'h00000073, 1'b0);
        `uvm_info("DEC_DIR", "TC08: ECALL", UVM_LOW)
 
        // ── TC09: EBREAK ──────────────────────────────────────
        // 32'h00100073 — funct12=1 → ebreak=1
        send_fixed(32'h00100073, 1'b0);
        `uvm_info("DEC_DIR", "TC09: EBREAK", UVM_LOW)
 
        // ── TC10: MRET ────────────────────────────────────────
        // 32'h30200073 — funct12=0x302 → mret=1
        send_fixed(32'h30200073, 1'b0);
        `uvm_info("DEC_DIR", "TC10: MRET", UVM_LOW)
 
        // ── TC11: CSR ─────────────────────────────────────────
        // CSRRW x1, mstatus, x2
        // op=0x73 funct3=1 → csr_enable=1
        // inst[31:20]=0x300(mstatus) inst[19:15]=rs1=2 inst[11:7]=rd=1 fn3=1
        send_fixed(32'h30011073, 1'b0);
        `uvm_info("DEC_DIR", "TC11: CSR CSRRW", UVM_LOW)
 
        // ── TC12: Illegal ─────────────────────────────────────
        // op_code=7'b0001111 (MISC-MEM/FENCE) → illegal_inst=1
        send_fixed(32'h0000000F, 1'b0);
        `uvm_info("DEC_DIR", "TC12: Illegal opcode 0x0F", UVM_LOW)
 
        // ── TC13: Stall=1 ─────────────────────────────────────
        // Valid R-type + stall_id=1 → ALL outputs=0
        send_fixed(32'h00A28333, 1'b1);
        `uvm_info("DEC_DIR", "TC13: R-Type with stall=1", UVM_LOW)
 
        // ── TC14: Stall toggle ────────────────────────────────
        // stall=1 then stall=0 with same instruction
        send_fixed(32'h06410093, 1'b1);   // stall=1 → all zeros
        send_fixed(32'h06410093, 1'b0);   // stall=0 → correct decode
        `uvm_info("DEC_DIR", "TC14: Stall toggle 1→0", UVM_LOW)
 
        `uvm_info("DEC_DIR_SEQ", "All directed TC01-TC14 done", UVM_LOW)
    endtask
 
endclass : inst_decoder_directed_seq
 
 
// ============================================================
// CONSTRAINED RANDOM SEQUENCE — TC17–TC20
// ============================================================
class inst_decoder_crv_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_crv_seq)
 
    int unsigned num_txns;
 
    function new(string name = "inst_decoder_crv_seq");
        super.new(name);
        num_txns = 500;
    endfunction
 
    virtual task body();
        inst_decoder_seq_item tx;
 
        // ── TC17: Valid opcodes only ──────────────────────────
        `uvm_info("DEC_CRV", "TC17: Valid opcode constrained random", UVM_LOW)
        repeat (num_txns) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                    stall_id == 1'b0;
                    instr[6:0] inside {
                        `OPC_R_TYPE, `OPC_I_ARITH, `OPC_LOAD,
                        `OPC_STORE,  `OPC_BRANCH,  `OPC_LUI,
                        `OPC_JAL,    `OPC_SYSTEM
                    };
                })
                `uvm_fatal("DEC_CRV_SEQ", "TC17 randomize failed")
            finish_item(tx);
        end
 
        // ── TC18: SYSTEM opcode — sweep funct12 ───────────────
        `uvm_info("DEC_CRV", "TC18: SYSTEM funct12 variants", UVM_LOW)
        // ECALL: funct12=0x000, funct3=0
        send_fixed({12'h000, 5'b0, 3'b000, 5'b0, 7'b1110011}, 1'b0);
        // EBREAK: funct12=0x001, funct3=0
        send_fixed({12'h001, 5'b0, 3'b000, 5'b0, 7'b1110011}, 1'b0);
        // MRET: funct12=0x302, funct3=0
        send_fixed({12'h302, 5'b0, 3'b000, 5'b0, 7'b1110011}, 1'b0);
        // CSR: funct12=mstatus, funct3=1
        send_fixed({12'h300, 5'b1, 3'b001, 5'b1, 7'b1110011}, 1'b0);
        // CSR: funct3=2 (CSRRS)
        send_fixed({12'h304, 5'd2, 3'b010, 5'd2, 7'b1110011}, 1'b0);
        // CSR: funct3=3 (CSRRC)
        send_fixed({12'h300, 5'b1, 3'b011, 5'b1, 7'b1110011}, 1'b0);
 
        // ── TC19: Register address space — x0 to x31 ─────────
        `uvm_info("DEC_CRV", "TC19: All 32 register addresses", UVM_LOW)
        for (int i = 0; i < 32; i++) begin
            // R-type: rs1=i, rs2=i, rd=i
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                    stall_id       == 1'b0;
                    instr[6:0]     == `OPC_R_TYPE;
                    instr[19:15]   == i;   // rs1
                    instr[24:20]   == i;   // rs2
                    instr[11:7]    == i;   // rd
                    instr[31:25]   == 7'b0;
                })
                `uvm_fatal("DEC_CRV_SEQ", "TC19 randomize failed")
            finish_item(tx);
        end
 
        // ── TC20: I-type immediate range 0–4095 ───────────────
        `uvm_info("DEC_CRV", "TC20: I-type imm range sweep", UVM_LOW)
        for (int imm_val = 0; imm_val < 4096; imm_val += 8) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                    stall_id     == 1'b0;
                    instr[6:0]   == `OPC_I_ARITH;
                    instr[31:20] == imm_val[11:0];
                    instr[14:12] == 3'b000;
                })
                `uvm_fatal("DEC_CRV_SEQ", "TC20 randomize failed")
            finish_item(tx);
        end
 
        `uvm_info("DEC_CRV_SEQ", "Constrained random TC17-TC20 done", UVM_LOW)
    endtask
 
endclass : inst_decoder_crv_seq
 
 
// ============================================================
// CORNER CASE SEQUENCE — TC21–TC26
// ============================================================
class inst_decoder_corner_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_corner_seq)
 
    function new(string name = "inst_decoder_corner_seq");
        super.new(name);
    endfunction
 
    virtual task body();
        // TC21: All-zero instruction — opcode=0 → illegal
        send_fixed(32'h00000000, 1'b0);
        `uvm_info("DEC_CORNER", "TC21: all-zeros inst", UVM_LOW)
 
        // TC22: All-ones instruction — opcode=7'h7F → illegal
        send_fixed(32'hFFFFFFFF, 1'b0);
        `uvm_info("DEC_CORNER", "TC22: all-ones inst", UVM_LOW)
 
        // TC23: Max I-type immediate (12'hFFF)
        // ADDI x1,x1,4095 — imm[11:0]=FFF
        send_fixed({12'hFFF, 5'b00001, 3'b000, 5'b00001, 7'b0010011}, 1'b0);
        `uvm_info("DEC_CORNER", "TC23: max I-type imm=0xFFF", UVM_LOW)
 
        // TC24: S-type zero immediate — both imm segments = 0
        // SW x1,0(x2) — imm[11:5]=0 imm[4:0]=0
        send_fixed({7'b0000000, 5'b00001, 5'b00010, 3'b010, 5'b00000, 7'b0100011}, 1'b0);
        `uvm_info("DEC_CORNER", "TC24: S-type zero imm", UVM_LOW)
 
        // TC25: rd=x0 — R-type writing to x0
        // ADD x0,x1,x2
        send_fixed({7'b0000000, 5'b00010, 5'b00001, 3'b000, 5'b00000, 7'b0110011}, 1'b0);
        `uvm_info("DEC_CORNER", "TC25: R-type rd=x0", UVM_LOW)
 
        // TC26: rs1=rs2=x5 — R-type same source registers
        // AND x6,x5,x5
        send_fixed({7'b0000000, 5'b00101, 5'b00101, 3'b111, 5'b00110, 7'b0110011}, 1'b0);
        `uvm_info("DEC_CORNER", "TC26: R-type rs1=rs2=x5", UVM_LOW)
 
        `uvm_info("DEC_CORNER_SEQ", "Corner cases TC21-TC26 done", UVM_LOW)
    endtask
 
endclass : inst_decoder_corner_seq
 
 
// ============================================================
// ERROR / ILLEGAL SEQUENCE — TC27–TC29
// ============================================================
class inst_decoder_error_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_error_seq)
 
    function new(string name = "inst_decoder_error_seq");
        super.new(name);
    endfunction
 
    virtual task body();
        // TC27: Reserved opcode A — FENCE 0x0F
        send_fixed(32'h0000000F, 1'b0);
        `uvm_info("DEC_ERR", "TC27: reserved opcode 0x0F (FENCE)", UVM_LOW)
 
        // TC28: 10 further undefined opcodes
        begin
            bit [6:0] undef_ops[10] = '{
                7'b0001011, 7'b0101011, 7'b1001011,
                7'b1011011, 7'b0011111, 7'b0111111,
                7'b1011111, 7'b1111111, 7'b0000111, 7'b0010111
            };
            foreach (undef_ops[i]) begin
                send_fixed({25'h0, undef_ops[i]}, 1'b0);
                `uvm_info("DEC_ERR",
                    $sformatf("TC28[%0d]: undef opcode=0x%02h", i, undef_ops[i]),
                    UVM_LOW)
            end
        end
 
        // TC29: SYSTEM + unknown funct12 + funct3=0
        // Should NOT set any flag — RTL falls through to no output
        send_fixed({12'hABC, 5'b0, 3'b000, 5'b0, 7'b1110011}, 1'b0);
        `uvm_info("DEC_ERR", "TC29: SYSTEM unknown funct12 funct3=0", UVM_LOW)
 
        `uvm_info("DEC_ERR_SEQ", "Error/illegal TC27-TC29 done", UVM_LOW)
    endtask
 
endclass : inst_decoder_error_seq
 
 
// ============================================================
// STRESS SEQUENCE — TC30–TC32
// ============================================================
class inst_decoder_stress_seq extends inst_decoder_base_seq;
 
    `uvm_object_utils(inst_decoder_stress_seq)
 
    function new(string name = "inst_decoder_stress_seq");
        super.new(name);
    endfunction
 
    virtual task body();
        inst_decoder_seq_item tx;
 
        // TC30: All 8 formats back-to-back, 1000 cycles
        `uvm_info("DEC_STRESS", "TC30: All formats back-to-back x1000", UVM_LOW)
        begin
            bit [31:0] format_insts[8] = '{
                32'h00A28333,  // R-type
                32'h06410093,  // I-type ALU
                32'h00822183,  // I-type Load
                32'h0053A623,  // S-type
                32'h00208463,  // B-type
                32'hABCDE537,  // U-type LUI
                32'h010000EF,  // J-type JAL
                32'h00000073   // SYSTEM ECALL
            };
            repeat (1000) begin
                foreach (format_insts[i])
                    send_fixed(format_insts[i], 1'b0);
            end
        end
 
        // TC31: Toggle stall every cycle, 2000 cycles
        `uvm_info("DEC_STRESS", "TC31: Stall hammer — toggle every cycle", UVM_LOW)
        for (int i = 0; i < 2000; i++) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                    stall_id == i[0];    // toggle every cycle
                })
                `uvm_fatal("DEC_STRESS_SEQ", "TC31 randomize failed")
            finish_item(tx);
        end
 
        // TC32: Max duration random — 50,000 random instruction cycles
        `uvm_info("DEC_STRESS", "TC32: 50,000 random cycles", UVM_LOW)
        repeat (50000) begin
            tx = inst_decoder_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize())
                `uvm_fatal("DEC_STRESS_SEQ", "TC32 randomize failed")
            finish_item(tx);
        end
 
        `uvm_info("DEC_STRESS_SEQ", "Stress TC30-TC32 done", UVM_LOW)
    endtask
 
endclass : inst_decoder_stress_seq
 
`endif // INST_DECODER_SEQUENCES_SV
