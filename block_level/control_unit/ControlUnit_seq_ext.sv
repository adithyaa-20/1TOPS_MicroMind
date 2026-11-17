`ifndef CU_SEQUENCE_EXT_SV
`define CU_SEQUENCE_EXT_SV

// ============================================================
// FILE    : ControlUnit_seq_ext.sv
// PURPOSE : Extra stimulus for the updated RTL (SYSTEM/CSR
//           decode added) plus exhaustive / history checks,
//           plus the verification-plan gap sequences (P<id>),
//           plus ISA-MAX (base + M-ext + CSR at max volume).
//           Include AFTER ControlUnit_seq.sv.
//
//   TC-701  CSR register form  (CSRRW/CSRRS/CSRRC)
//   TC-702  CSR immediate form (CSRRWI/CSRRSI/CSRRCI)
//   TC-703  ECALL/EBREAK/MRET (fn_3=0) + reserved fn_3=4
//   TC-704  SYSTEM fn_3 x fn_7 sweep (fn_7 must be ignored)
//   TC-705  JALR <-> SYSTEM interleave (dead-branch regression)
//   TC-706  Single-bit-flip of every valid opcode
//   TC-707  R-type exhaustive fn_3 x fn_7  (8 x 128)
//   TC-708  I-type exhaustive fn_3 x fn_7  (8 x 128)
//   TC-709  All 128 opcodes x 8 fn_3 x {NORMAL,ALT,MEXT}
//   TC-710  A,B,A history-independence check
//   TC-711  Weighted random over all 11 decoded opcodes
//   ISA-MAX Base / M-ext / CSR max-volume pass (run at the end
//           of EVERY test by cu_base_test::phase_ready_to_end)
//
//   Plan-gap sequences (P<id> = verification plan TC-<id>):
//   P115  SYSTEM fn_3=0 with ECALL/EBREAK/MRET/WFI/SFENCE fn_7
//   P203  all 128 fn_7 on every decoded opcode
//   P205  all 128 opcodes x all 128 fn_7
//   P206  EXHAUSTIVE op_code x fn_3 x fn_7 = 131,072 vectors
//   P308  boundary encodings
//   P502  valid -> invalid
//   P503  invalid -> valid
//   P504  change only opcode
//   P505  change only fn_3
//   P506  change only fn_7
//   P507  one-bit mutation of all 17 input bits
//   P508  repeated identical inputs
//   P509  alternating valid / invalid
// ============================================================

// ------------------------------------------------------------
// Common helper base: drives exact values (no randomize needed)
// ------------------------------------------------------------
class cu_ext_base_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_ext_base_seq)
    function new(string name = "cu_ext_base_seq");
        super.new(name);
    endfunction

    task send_tx(bit [6:0] opc, bit [2:0] f3, bit [6:0] f7, string nm);
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        tx.cu_op_code = opc;
        tx.cu_fn_3    = f3;
        tx.cu_fn_7    = f7;
        tx.trans_type = nm;
        finish_item(tx);
    endtask

    // 11 decoded opcodes in the RTL
    function bit [6:0] valid_opc(int i);
        case (i)
            0:  return `OPCODE_RTYPE;
            1:  return `OPCODE_ITYPE;
            2:  return `OPCODE_LTYPE;
            3:  return `OPCODE_STYPE;
            4:  return `OPCODE_BTYPE;
            5:  return `OPCODE_JAL;
            6:  return `OPCODE_JALR;
            7:  return `OPCODE_LUI;
            8:  return `OPCODE_AUIPC;
            9:  return `OPCODE_FENCE;
            default: return `OPCODE_SYSTEM;
        endcase
    endfunction

    function bit [6:0] pick_f7(int sel);
        case (sel)
            0:       return `FUNCT7_NORMAL;
            1:       return `FUNCT7_ALT;
            2:       return `FUNCT7_MEXT;
            default: return 7'($urandom_range(0,127));
        endcase
    endfunction

endclass


// TC-701 -------------------------------------------------------
class cu_tc701_csr_reg_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc701_csr_reg_seq)
    function new(string name = "cu_tc701_csr_reg_seq"); super.new(name); endfunction
    task body();
        // fn_3 = 1,2,3 ; fn_7 varied (4 values) -> must not matter
        for (int f3 = 1; f3 <= 3; f3++)
            for (int s = 0; s < 4; s++)
                send_tx(`OPCODE_SYSTEM, 3'(f3), pick_f7(s), "TC701_CSR_REG");
        `uvm_info("TC701","CSR register-form done", UVM_LOW)
    endtask
endclass

// TC-702 -------------------------------------------------------
class cu_tc702_csr_imm_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc702_csr_imm_seq)
    function new(string name = "cu_tc702_csr_imm_seq"); super.new(name); endfunction
    task body();
        // fn_3 = 5,6,7 ; use_rs1 MUST be 0 (zimm is not a register)
        for (int f3 = 5; f3 <= 7; f3++)
            for (int s = 0; s < 4; s++)
                send_tx(`OPCODE_SYSTEM, 3'(f3), pick_f7(s), "TC702_CSR_IMM");
        `uvm_info("TC702","CSR immediate-form done", UVM_LOW)
    endtask
endclass

// TC-703 -------------------------------------------------------
class cu_tc703_sys_priv_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc703_sys_priv_seq)
    function new(string name = "cu_tc703_sys_priv_seq"); super.new(name); endfunction
    task body();
        // fn_3=0 (ECALL/EBREAK/MRET) and fn_3=4 (reserved): no reg write
        for (int s = 0; s < 6; s++) begin
            send_tx(`OPCODE_SYSTEM, 3'b000, pick_f7(s % 4), "TC703_SYS_F3_0");
            send_tx(`OPCODE_SYSTEM, 3'b100, pick_f7(s % 4), "TC703_SYS_F3_4");
        end
        `uvm_info("TC703","SYSTEM no-CSR done", UVM_LOW)
    endtask
endclass

// TC-704 -------------------------------------------------------
class cu_tc704_sys_sweep_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc704_sys_sweep_seq)
    function new(string name = "cu_tc704_sys_sweep_seq"); super.new(name); endfunction
    task body();
        bit [6:0] f7s[5];
        f7s = '{`FUNCT7_NORMAL, `FUNCT7_ALT, `FUNCT7_MEXT, 7'h7F, 7'h55};
        for (int f3 = 0; f3 <= 7; f3++)
            foreach (f7s[i])
                send_tx(`OPCODE_SYSTEM, 3'(f3), f7s[i], "TC704_SYS_SWEEP");
        `uvm_info("TC704","SYSTEM fn_3 x fn_7 sweep done", UVM_LOW)
    endtask
endclass

// TC-705 -------------------------------------------------------
class cu_tc705_decode_shadow_seq extends cu_ext_base_seq;
    int unsigned rounds;
    `uvm_object_utils(cu_tc705_decode_shadow_seq)
    function new(string name = "cu_tc705_decode_shadow_seq");
        super.new(name);
        rounds = 5;
    endfunction
    task body();
        // JALR(f3) -> SYSTEM(f3) -> JALR(f3) for every f3.
        // Guards the old bug where SYSTEM was nested under JALR.
        repeat (rounds)
            for (int f3 = 0; f3 <= 7; f3++) begin
                send_tx(`OPCODE_JALR,   3'(f3), pick_f7(3), "TC705_JALR");
                send_tx(`OPCODE_SYSTEM, 3'(f3), pick_f7(3), "TC705_SYS");
                send_tx(`OPCODE_JALR,   3'(f3), pick_f7(3), "TC705_JALR");
            end
        `uvm_info("TC705","JALR/SYSTEM interleave done", UVM_LOW)
    endtask
endclass

// TC-706 -------------------------------------------------------
class cu_tc706_bitflip_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc706_bitflip_seq)
    function new(string name = "cu_tc706_bitflip_seq"); super.new(name); endfunction
    task body();
        bit [6:0] opc;
        bit [2:0] f3s[2];
        f3s = '{3'b000, 3'b101};
        // Each flipped opcode is either illegal (must decode to defaults)
        // or another valid opcode (must decode as that one).
        for (int i = 0; i < 11; i++)
            for (int b = 0; b < 7; b++) begin
                opc = valid_opc(i) ^ (7'b1 << b);
                foreach (f3s[k])
                    for (int s = 0; s < 2; s++)
                        send_tx(opc, f3s[k], pick_f7(s), "TC706_BITFLIP");
            end
        `uvm_info("TC706","Opcode bit-flip sweep done", UVM_LOW)
    endtask
endclass

// TC-707 -------------------------------------------------------
class cu_tc707_rtype_exhaustive_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc707_rtype_exhaustive_seq)
    function new(string name = "cu_tc707_rtype_exhaustive_seq"); super.new(name); endfunction
    task body();
        for (int f3 = 0; f3 <= 7; f3++)
            for (int f7 = 0; f7 <= 127; f7++)
                send_tx(`OPCODE_RTYPE, 3'(f3), 7'(f7), "TC707_RTYPE_EXH");
        `uvm_info("TC707","R-type exhaustive done (1024)", UVM_LOW)
    endtask
endclass

// TC-708 -------------------------------------------------------
class cu_tc708_itype_exhaustive_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc708_itype_exhaustive_seq)
    function new(string name = "cu_tc708_itype_exhaustive_seq"); super.new(name); endfunction
    task body();
        for (int f3 = 0; f3 <= 7; f3++)
            for (int f7 = 0; f7 <= 127; f7++)
                send_tx(`OPCODE_ITYPE, 3'(f3), 7'(f7), "TC708_ITYPE_EXH");
        `uvm_info("TC708","I-type exhaustive done (1024)", UVM_LOW)
    endtask
endclass

// TC-709 -------------------------------------------------------
class cu_tc709_opc_fn3_exhaustive_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_tc709_opc_fn3_exhaustive_seq)
    function new(string name = "cu_tc709_opc_fn3_exhaustive_seq"); super.new(name); endfunction
    task body();
        for (int o = 0; o <= 127; o++)
            for (int f3 = 0; f3 <= 7; f3++)
                for (int s = 0; s < 3; s++)
                    send_tx(7'(o), 3'(f3), pick_f7(s), "TC709_OPC_F3_EXH");
        `uvm_info("TC709","Opcode x fn_3 exhaustive done (3072)", UVM_LOW)
    endtask
endclass

// TC-710 -------------------------------------------------------
class cu_tc710_no_history_seq extends cu_ext_base_seq;
    int unsigned num_pairs;
    `uvm_object_utils(cu_tc710_no_history_seq)
    function new(string name = "cu_tc710_no_history_seq");
        super.new(name);
        num_pairs = 300;
    endfunction
    task body();
        int ia, ib;
        bit [2:0] fa, fb;
        bit [6:0] ga, gb;
        repeat (num_pairs) begin
            ia = $urandom_range(0,10);  ib = $urandom_range(0,10);
            fa = 3'($urandom_range(0,7)); fb = 3'($urandom_range(0,7));
            ga = pick_f7($urandom_range(0,3)); gb = pick_f7($urandom_range(0,3));
            send_tx(valid_opc(ia), fa, ga, "TC710_A1");
            send_tx(valid_opc(ib), fb, gb, "TC710_B");
            send_tx(valid_opc(ia), fa, ga, "TC710_A2");  // must equal A1
        end
        `uvm_info("TC710","History-independence done", UVM_LOW)
    endtask
endclass

// TC-711 -------------------------------------------------------
class cu_tc711_weighted_all_seq extends riscv_base_sequence #(cu_seq_item);
    int unsigned num_tx;
    `uvm_object_utils(cu_tc711_weighted_all_seq)
    function new(string name = "cu_tc711_weighted_all_seq");
        super.new(name);
        num_tx = 2000;
    endfunction
    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code dist {
                    `OPCODE_RTYPE  := 15, `OPCODE_ITYPE := 15,
                    `OPCODE_LTYPE  := 8,  `OPCODE_STYPE := 8,
                    `OPCODE_BTYPE  := 8,  `OPCODE_JAL   := 5,
                    `OPCODE_JALR   := 5,  `OPCODE_LUI   := 5,
                    `OPCODE_AUIPC  := 5,  `OPCODE_FENCE := 4,
                    `OPCODE_SYSTEM := 20
                };
            }) `uvm_fatal("TC711","Randomize failed")
            tx.trans_type = "TC711_WEIGHTED_ALL";
            finish_item(tx);
        end
        `uvm_info("TC711", $sformatf("Weighted-all done: %0d tx", num_tx), UVM_LOW)
    endtask
endclass


// ============================================================
// ══ ISA-MAX : BASE + M-EXT + CSR AT MAXIMUM VOLUME ══════════
// Run at the end of every test (see cu_base_test).
// Transactions per run (defaults):
//   1. BASE exhaustive   10 opc x 8 fn_3 x 128 fn_7 = 10240
//   2. M-EXT             32 rounds x 8 ops          =   256
//   3. CSR exhaustive    8 fn_3 x 128 fn_7          =  1024
//      CSR repeated      32 rounds x 6 forms        =   192
//   4. Random interleave of BASE / M-EXT / CSR      =  6000
//                                           total  ~= 17712
// ============================================================
class cu_isa_max_seq extends cu_ext_base_seq;

    int unsigned mext_rounds = 32;    // repeats of the 8 M-ext ops
    int unsigned csr_rounds  = 32;    // repeats of the 6 CSR forms
    int unsigned mix_tx      = 6000;  // randomly interleaved BASE/MEXT/CSR

    `uvm_object_utils(cu_isa_max_seq)
    function new(string name = "cu_isa_max_seq"); super.new(name); endfunction

    task body();
        bit [2:0] csr_f3[6];
        csr_f3 = '{3'd1, 3'd2, 3'd3, 3'd5, 3'd6, 3'd7};

        // 1. BASE exhaustive (R,I,L,S,B,JAL,JALR,LUI,AUIPC,FENCE)
        //    R-type here also sweeps fn_7=MEXT for every fn_3.
        for (int i = 0; i < 10; i++)
            for (int f3 = 0; f3 < 8; f3++)
                for (int f7 = 0; f7 < 128; f7++)
                    send_tx(valid_opc(i), 3'(f3), 7'(f7), "ISA_BASE_EXH");

        // 2. M-EXT: MUL MULH MULHSU MULHU DIV DIVU REM REMU, repeated
        repeat (mext_rounds)
            for (int f3 = 0; f3 < 8; f3++)
                send_tx(`OPCODE_RTYPE, 3'(f3), `FUNCT7_MEXT, "ISA_MEXT");

        // 3. CSR / SYSTEM exhaustive: 8 fn_3 x 128 fn_7
        for (int f3 = 0; f3 < 8; f3++)
            for (int f7 = 0; f7 < 128; f7++)
                send_tx(`OPCODE_SYSTEM, 3'(f3), 7'(f7), "ISA_CSR_EXH");

        //    CSRRW/S/C + CSRRWI/SI/CI repeated with varied fn_7
        repeat (csr_rounds)
            foreach (csr_f3[k])
                send_tx(`OPCODE_SYSTEM, csr_f3[k],
                        pick_f7($urandom_range(0,3)), "ISA_CSR_REP");

        // 4. Random interleave of the three classes (ordering / history)
        repeat (mix_tx) begin
            case ($urandom_range(0,2))
                0: send_tx(valid_opc($urandom_range(0,9)), 3'($urandom),
                           pick_f7($urandom_range(0,3)), "ISA_MIX_BASE");
                1: send_tx(`OPCODE_RTYPE,  3'($urandom), `FUNCT7_MEXT, "ISA_MIX_MEXT");
                2: send_tx(`OPCODE_SYSTEM, 3'($urandom),
                           pick_f7($urandom_range(0,3)), "ISA_MIX_CSR");
            endcase
        end
        `uvm_info("ISA_MAX", "Base + M-ext + CSR max pass done", UVM_LOW)
    endtask
endclass


// ============================================================
// ══ VERIFICATION-PLAN GAP SEQUENCES (P<id> = plan TC-<id>) ══
// ============================================================

class cu_plan_base_seq extends cu_ext_base_seq;
    `uvm_object_utils(cu_plan_base_seq)
    function new(string name = "cu_plan_base_seq"); super.new(name); endfunction

    function bit is_legal_opc(bit [6:0] o);
        for (int i = 0; i < 11; i++)
            if (valid_opc(i) == o) return 1'b1;
        return 1'b0;
    endfunction

    // n-th of the 117 undecoded opcodes (wraps)
    function bit [6:0] illegal_opc(int n);
        int k    = 0;
        int want = n % 117;
        for (int o = 0; o < 128; o++) begin
            if (!is_legal_opc(7'(o))) begin
                if (k == want) return 7'(o);
                k++;
            end
        end
        return 7'h7F;
    endfunction

    // fixed fn_7 set: NORMAL, ALT, MEXT, all-ones
    function bit [6:0] f7_at(int s);
        case (s % 4)
            0:       return `FUNCT7_NORMAL;
            1:       return `FUNCT7_ALT;
            2:       return `FUNCT7_MEXT;
            default: return 7'h7F;
        endcase
    endfunction
endclass

// P115: SYSTEM fn_3=0 with ECALL/EBREAK(0x00) MRET(0x18) WFI/SRET(0x08) SFENCE(0x09)
class cu_p115_priv_enc_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p115_priv_enc_seq)
    function new(string name = "cu_p115_priv_enc_seq"); super.new(name); endfunction
    task body();
        bit [6:0] f7s[5];
        f7s = '{7'h00, 7'h18, 7'h08, 7'h09, 7'h7F};
        foreach (f7s[i])
            send_tx(`OPCODE_SYSTEM, 3'b000, f7s[i], "P115_PRIV_ENC");
        `uvm_info("P115", "Privileged fn_7 encodings done", UVM_LOW)
    endtask
endclass

// P203: all 128 fn_7 on every decoded opcode
class cu_p203_fn7_all_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p203_fn7_all_seq)
    function new(string name = "cu_p203_fn7_all_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            for (int f7 = 0; f7 < 128; f7++)
                send_tx(valid_opc(i), 3'((f7 + i) % 8), 7'(f7), "P203_FN7_ALL");
        `uvm_info("P203", "fn_7 sweep on all decoded opcodes done (1408)", UVM_LOW)
    endtask
endclass

// P205: 128 opcodes x 128 fn_7
class cu_p205_opc_fn7_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p205_opc_fn7_seq)
    function new(string name = "cu_p205_opc_fn7_seq"); super.new(name); endfunction
    task body();
        for (int o = 0; o < 128; o++)
            for (int f7 = 0; f7 < 128; f7++)
                send_tx(7'(o), 3'((o + f7) % 8), 7'(f7), "P205_OPC_FN7");
        `uvm_info("P205", "opcode x fn_7 done (16384)", UVM_LOW)
    endtask
endclass

// P206: exhaustive 131,072 vectors (use +MAX_CYCLES, see cu_plan_exhaustive_test)
class cu_p206_exhaustive_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p206_exhaustive_seq)
    function new(string name = "cu_p206_exhaustive_seq"); super.new(name); endfunction
    task body();
        for (int o = 0; o < 128; o++)
            for (int f3 = 0; f3 < 8; f3++)
                for (int f7 = 0; f7 < 128; f7++)
                    send_tx(7'(o), 3'(f3), 7'(f7), "P206_EXH");
        `uvm_info("P206", "Exhaustive sweep done (131072 vectors)", UVM_LOW)
    endtask
endclass

// P308: boundary encodings
class cu_p308_boundary_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p308_boundary_seq)
    function new(string name = "cu_p308_boundary_seq"); super.new(name); endfunction
    task body();
        bit [6:0] o;
        bit [6:0] fb[10];

        // opcode +/-1 around every decoded opcode
        for (int i = 0; i < 11; i++)
            for (int d = 0; d < 2; d++) begin
                o = (d == 0) ? (valid_opc(i) + 7'd1) : (valid_opc(i) - 7'd1);
                for (int f3 = 0; f3 < 8; f3++)
                    for (int s = 0; s < 4; s++)
                        send_tx(o, 3'(f3), f7_at(s), "P308_OPC_NEIGHBOUR");
            end

        // fn_7 +/-1 around NORMAL / ALT / MEXT on R-type, I-type, SYSTEM
        fb[0] = 7'(`FUNCT7_NORMAL) + 7'd1;
        fb[1] = 7'(`FUNCT7_NORMAL) - 7'd1;
        fb[2] = 7'(`FUNCT7_ALT)    + 7'd1;
        fb[3] = 7'(`FUNCT7_ALT)    - 7'd1;
        fb[4] = 7'(`FUNCT7_MEXT)   + 7'd1;
        fb[5] = 7'(`FUNCT7_MEXT)   - 7'd1;
        fb[6] = 7'h3F;  fb[7] = 7'h40;  fb[8] = 7'h7E;  fb[9] = 7'h7F;
        for (int k = 0; k < 3; k++)
            for (int f3 = 0; f3 < 8; f3++)
                foreach (fb[j])
                    send_tx((k == 0) ? `OPCODE_RTYPE :
                            (k == 1) ? `OPCODE_ITYPE : `OPCODE_SYSTEM,
                            3'(f3), fb[j], "P308_FN7_NEIGHBOUR");
        `uvm_info("P308", "Boundary encodings done", UVM_LOW)
    endtask
endclass

// P502: valid -> invalid
class cu_p502_valid_to_invalid_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p502_valid_to_invalid_seq)
    function new(string name = "cu_p502_valid_to_invalid_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            for (int f3 = 0; f3 < 8; f3++) begin
                send_tx(valid_opc(i),            3'(f3), f7_at(f3), "P502_VALID");
                send_tx(illegal_opc(i * 8 + f3), 3'(f3), f7_at(f3), "P502_INVALID");
            end
        `uvm_info("P502", "valid->invalid done", UVM_LOW)
    endtask
endclass

// P503: invalid -> valid
class cu_p503_invalid_to_valid_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p503_invalid_to_valid_seq)
    function new(string name = "cu_p503_invalid_to_valid_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            for (int f3 = 0; f3 < 8; f3++) begin
                send_tx(illegal_opc(i * 8 + f3), 3'(f3), f7_at(f3), "P503_INVALID");
                send_tx(valid_opc(i),            3'(f3), f7_at(f3), "P503_VALID");
            end
        `uvm_info("P503", "invalid->valid done", UVM_LOW)
    endtask
endclass

// P504: only opcode changes
class cu_p504_only_opc_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p504_only_opc_seq)
    function new(string name = "cu_p504_only_opc_seq"); super.new(name); endfunction
    task body();
        for (int f3 = 0; f3 < 8; f3++)
            for (int s = 0; s < 4; s++)
                for (int o = 0; o < 128; o++)
                    send_tx(7'(o), 3'(f3), f7_at(s), "P504_ONLY_OPC");
        `uvm_info("P504", "opcode-only sweep done (4096)", UVM_LOW)
    endtask
endclass

// P505: only fn_3 changes
class cu_p505_only_fn3_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p505_only_fn3_seq)
    function new(string name = "cu_p505_only_fn3_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            for (int s = 0; s < 4; s++)
                for (int f3 = 0; f3 < 8; f3++)
                    send_tx(valid_opc(i), 3'(f3), f7_at(s), "P505_ONLY_FN3");
        `uvm_info("P505", "fn_3-only sweep done", UVM_LOW)
    endtask
endclass

// P506: only fn_7 changes
class cu_p506_only_fn7_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p506_only_fn7_seq)
    function new(string name = "cu_p506_only_fn7_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            for (int f3 = 0; f3 < 8; f3++)
                for (int f7 = 0; f7 < 128; f7++)
                    send_tx(valid_opc(i), 3'(f3), 7'(f7), "P506_ONLY_FN7");
        `uvm_info("P506", "fn_7-only sweep done (11264)", UVM_LOW)
    endtask
endclass

// P507: one-bit mutation of all 17 input bits (base -> flip -> base)
class cu_p507_bitmut_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p507_bitmut_seq)
    function new(string name = "cu_p507_bitmut_seq"); super.new(name); endfunction
    task body();
        bit [6:0] opc, g;
        bit [2:0] f;
        for (int i = 0; i < 11; i++)
            for (int f3 = 0; f3 < 8; f3++)
                for (int s = 0; s < 3; s++) begin
                    opc = valid_opc(i);  f = 3'(f3);  g = f7_at(s);
                    send_tx(opc, f, g, "P507_BASE");
                    for (int b = 0; b < 17; b++) begin
                        if (b < 7)
                            send_tx(opc ^ (7'b1 << b),          f, g, "P507_FLIP_OPC");
                        else if (b < 10)
                            send_tx(opc, f ^ (3'b1 << (b-7)),   g,    "P507_FLIP_FN3");
                        else
                            send_tx(opc, f, g ^ (7'b1 << (b-10)),     "P507_FLIP_FN7");
                        send_tx(opc, f, g, "P507_BACK");
                    end
                end
        `uvm_info("P507", "One-bit mutation sweep done", UVM_LOW)
    endtask
endclass

// P508: repeated identical inputs
class cu_p508_repeat_seq extends cu_plan_base_seq;
    `uvm_object_utils(cu_p508_repeat_seq)
    function new(string name = "cu_p508_repeat_seq"); super.new(name); endfunction
    task body();
        for (int i = 0; i < 11; i++)
            repeat (10)
                send_tx(valid_opc(i), 3'(i % 8), f7_at(i), "P508_REPEAT");
        `uvm_info("P508", "Repeated identical inputs done", UVM_LOW)
    endtask
endclass

// P509: alternating valid / invalid
class cu_p509_alternate_seq extends cu_plan_base_seq;
    int unsigned num_pairs;
    `uvm_object_utils(cu_p509_alternate_seq)
    function new(string name = "cu_p509_alternate_seq");
        super.new(name);
        num_pairs = 400;
    endfunction
    task body();
        repeat (num_pairs) begin
            int i = $urandom_range(0, 10);
            send_tx(valid_opc(i), 3'($urandom_range(0, 7)),
                    f7_at($urandom_range(0, 3)), "P509_VALID");
            send_tx(illegal_opc($urandom_range(0, 116)), 3'($urandom_range(0, 7)),
                    f7_at($urandom_range(0, 3)), "P509_INVALID");
        end
        `uvm_info("P509", "Alternating valid/invalid done", UVM_LOW)
    endtask
endclass


// ============================================================
// REGRESSION EXT — original regression + all new sequences
// (P206 exhaustive is NOT included: run cu_plan_exhaustive_test)
// (ISA-MAX is NOT included here: cu_base_test runs it after
//  every test, including this one)
// ============================================================
class cu_regression_ext_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_regression_ext_seq)
    function new(string name = "cu_regression_ext_seq"); super.new(name); endfunction

    `define CU_RUN(SEQ_T, NAME) \
        begin \
            SEQ_T s; \
            s = SEQ_T::type_id::create(NAME); \
            s.start(m_sequencer); \
        end

    task body();
        `uvm_info("CU_REGR","═══ ORIGINAL REGRESSION ═══", UVM_LOW)
        `CU_RUN(cu_regression_seq, "regr_base")

        `uvm_info("CU_REGR","═══ SYSTEM / CSR ═══", UVM_LOW)
        `CU_RUN(cu_tc701_csr_reg_seq,        "tc701")
        `CU_RUN(cu_tc702_csr_imm_seq,        "tc702")
        `CU_RUN(cu_tc703_sys_priv_seq,       "tc703")
        `CU_RUN(cu_tc704_sys_sweep_seq,      "tc704")
        `CU_RUN(cu_tc705_decode_shadow_seq,  "tc705")

        `uvm_info("CU_REGR","═══ DECODER ROBUSTNESS ═══", UVM_LOW)
        `CU_RUN(cu_tc706_bitflip_seq,             "tc706")
        `CU_RUN(cu_tc707_rtype_exhaustive_seq,    "tc707")
        `CU_RUN(cu_tc708_itype_exhaustive_seq,    "tc708")
        `CU_RUN(cu_tc709_opc_fn3_exhaustive_seq,  "tc709")
        `CU_RUN(cu_tc710_no_history_seq,          "tc710")
        `CU_RUN(cu_tc711_weighted_all_seq,        "tc711")

        `uvm_info("CU_REGR","═══ PLAN GAPS ═══", UVM_LOW)
        `CU_RUN(cu_p115_priv_enc_seq,         "p115")
        `CU_RUN(cu_p308_boundary_seq,         "p308")
        `CU_RUN(cu_p502_valid_to_invalid_seq, "p502")
        `CU_RUN(cu_p503_invalid_to_valid_seq, "p503")
        `CU_RUN(cu_p504_only_opc_seq,         "p504")
        `CU_RUN(cu_p505_only_fn3_seq,         "p505")
        `CU_RUN(cu_p506_only_fn7_seq,         "p506")
        `CU_RUN(cu_p507_bitmut_seq,           "p507")
        `CU_RUN(cu_p508_repeat_seq,           "p508")
        `CU_RUN(cu_p509_alternate_seq,        "p509")
        `CU_RUN(cu_p203_fn7_all_seq,          "p203")
        `CU_RUN(cu_p205_opc_fn7_seq,          "p205")

        `uvm_info("CU_REGR","═══ CLOSURE ═══", UVM_LOW)
        `CU_RUN(cu_tc998_assert_closure_seq, "tc998_x")
        `CU_RUN(cu_tc999_cov_closure_seq,    "tc999_x")
        `CU_RUN(cu_tc1000_else_closure_seq,  "tc1000_x")
        `CU_RUN(cu_tc_final_assert_seq,      "tc_final_x")

        `uvm_info("CU_REGR","EXTENDED REGRESSION COMPLETE", UVM_LOW)
    endtask

    `undef CU_RUN

endclass

`endif // CU_SEQUENCE_EXT_SV
