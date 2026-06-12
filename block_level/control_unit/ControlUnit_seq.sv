`ifndef CU_SEQUENCE_SV
`define CU_SEQUENCE_SV

// ============================================================
// FILE    : cu_sequence.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Complete stimulus library — every sequence mapped
//           1-to-1 with Verification Plan v1.0 test cases
//
// ── SANITY ─────────────────────────────────────────────────
//   cu_sanity_seq              TC-001
//
// ── DIRECTED (TC-101..TC-120) ──────────────────────────────
//   cu_tc101_rtype_add_seq     TC-101  R-TYPE ADD
//   cu_tc102_rtype_sub_seq     TC-102  R-TYPE SUB
//   cu_tc103_rtype_sll_seq     TC-103  R-TYPE SLL
//   cu_tc104_rtype_srl_sra_seq TC-104  R-TYPE SRL / SRA
//   cu_tc105_mext_mul_seq      TC-105  M-EXT MUL
//   cu_tc106_mext_sweep_seq    TC-106  M-EXT DIV/REM sweep
//   cu_tc107_addi_seq          TC-107  ADDI
//   cu_tc108_srli_srai_seq     TC-108  SRLI vs SRAI
//   cu_tc109_itype_sweep_seq   TC-109  All I-type ops
//   cu_tc110_load_seq          TC-110  LB/LH/LW/LBU/LHU
//   cu_tc111_store_seq         TC-111  SB/SH/SW
//   cu_tc112_branch_seq        TC-112  BEQ/BNE/BLT/BGE
//   cu_tc113_branch_u_seq      TC-113  BLTU/BGEU
//   cu_tc114_lui_seq           TC-114  LUI
//   cu_tc115_auipc_seq         TC-115  AUIPC
//   cu_tc116_jal_seq           TC-116  JAL
//   cu_tc117_jalr_seq          TC-117  JALR fn_3=0
//   cu_tc118_opcode_id_seq     TC-118  op_code_id passthrough
//   cu_tc119_fn3_id_seq        TC-119  fn_3_id passthrough
//   cu_tc120_mem_mutex_seq     TC-120  mem_wr+mem_r mutex
//
// ── RANDOM (TC-201..TC-202) ────────────────────────────────
//   cu_tc201_full_random_seq   TC-201  Full random op_code sweep
//   cu_tc202_rtype_random_seq  TC-202  R-TYPE fn_3/fn_7 random
//
// ── CONSTRAINED RANDOM (TC-301..TC-305) ────────────────────
//   cu_tc301_weighted_seq      TC-301  Weighted opcode distribution
//   cu_tc302_mext_focus_seq    TC-302  M-extension focus
//   cu_tc303_ls_pair_seq       TC-303  Load/Store pairing
//   cu_tc304_branch_cov_seq    TC-304  Branch type coverage
//   cu_tc305_jalr_fn3_nr0_seq  TC-305  JALR fn_3!=0 constrained
//
// ── CORNER CASES (TC-401..TC-406) ──────────────────────────
//   cu_tc401_allzero_seq       TC-401  All-zero inputs
//   cu_tc402_allones_seq       TC-402  All-ones inputs
//   cu_tc403_opcode_sweep_seq  TC-403  Max valid opcode sequence
//   cu_tc404_remu_edge_seq     TC-404  Simultaneous extreme (REMU)
//   cu_tc405_jalr_boundary_seq TC-405  JALR fn_3 boundary
//   cu_tc406_store_use_rs2_seq TC-406  Store with use_rs2
//
// ── ERROR / ILLEGAL (TC-501..TC-504) ───────────────────────
//   cu_tc501_illegal_opc_seq   TC-501  Illegal opcode sweep
//   cu_tc502_undef_fn3_seq     TC-502  Undefined fn_3 for R-type
//   cu_tc503_jalr_bad_fn3_seq  TC-503  JALR fn_3=1..7
//   cu_tc504_itype_bad_fn7_seq TC-504  Undefined fn_7 for I-type fn_3=5
//
// ── STRESS (TC-601..TC-603) ────────────────────────────────
//   cu_tc601_b2b_toggle_seq    TC-601  Back-to-back opcode toggling
//   cu_tc602_rtype_sweep_seq   TC-602  Rapid fn_3/fn_7 sweep
//   cu_tc603_max_random_seq    TC-603  Maximum duration random
//
// ── REGRESSION ─────────────────────────────────────────────
//   cu_regression_seq                  All TCs in plan order
// ============================================================


// ============================================================
// ══ SANITY ══════════════════════════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-001 — PowerOn Sanity
// Stimulus : op_code=R-TYPE, fn_3=0, fn_7=NORMAL; hold 10ns
// Expected : reg_wr=1, alu_ctrl=ALU_ADD, alu_src=0,
//            use_rs1=use_rs2=1, no X/Z on any output
// ------------------------------------------------------------
class cu_sanity_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_sanity_seq)
    function new(string name = "cu_sanity_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b000;
            cu_fn_7    == `FUNCT7_NORMAL;
        }) `uvm_fatal("TC001","Randomize failed")
        tx.trans_type = "TC001_SANITY";
        finish_item(tx);
        `uvm_info("TC001","PowerOn sanity done", UVM_LOW)
    endtask

endclass


// ============================================================
// ══ DIRECTED TEST CASES ═════════════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-101 — R-TYPE ADD
// op_code=R-TYPE, fn_3=0, fn_7=NORMAL
// Expected: ALU_ADD, result_src=ALU, reg_wr=1, use_rs1=use_rs2=1
// ------------------------------------------------------------
class cu_tc101_rtype_add_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc101_rtype_add_seq)
    function new(string name = "cu_tc101_rtype_add_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b000;
            cu_fn_7    == `FUNCT7_NORMAL;
        }) `uvm_fatal("TC101","Randomize failed")
        tx.trans_type = "TC101_RTYPE_ADD";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-102 — R-TYPE SUB
// op_code=R-TYPE, fn_3=0, fn_7=ALT
// Expected: ALU_SUB, result_src=ALU, reg_wr=1
// ------------------------------------------------------------
class cu_tc102_rtype_sub_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc102_rtype_sub_seq)
    function new(string name = "cu_tc102_rtype_sub_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b000;
            cu_fn_7    == `FUNCT7_ALT;
        }) `uvm_fatal("TC102","Randomize failed")
        tx.trans_type = "TC102_RTYPE_SUB";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-103 — R-TYPE SLL
// op_code=R-TYPE, fn_3=1, fn_7=NORMAL
// Expected: ALU_SLL, result_src=ALU, reg_wr=1
// ------------------------------------------------------------
class cu_tc103_rtype_sll_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc103_rtype_sll_seq)
    function new(string name = "cu_tc103_rtype_sll_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b001;
            cu_fn_7    == `FUNCT7_NORMAL;
        }) `uvm_fatal("TC103","Randomize failed")
        tx.trans_type = "TC103_RTYPE_SLL";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-104 — R-TYPE SRL / SRA
// fn_3=5, fn_7=NORMAL → ALU_SRL ; fn_7=ALT → ALU_SRA
// Expected: fn_7 correctly disambiguates shift direction
// ------------------------------------------------------------
class cu_tc104_rtype_srl_sra_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc104_rtype_srl_sra_seq)
    function new(string name = "cu_tc104_rtype_srl_sra_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // SRL
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b101;
            cu_fn_7    == `FUNCT7_NORMAL;
        }) `uvm_fatal("TC104","SRL randomize failed")
        tx.trans_type = "TC104_RTYPE_SRL";
        finish_item(tx);

        // SRA
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b101;
            cu_fn_7    == `FUNCT7_ALT;
        }) `uvm_fatal("TC104","SRA randomize failed")
        tx.trans_type = "TC104_RTYPE_SRA";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-105 — M-EXT MUL
// op_code=R-TYPE, fn_3=0, fn_7=MEXT
// Expected: ALU_MUL, result_src=RESULT_MD, reg_wr=1
// ------------------------------------------------------------
class cu_tc105_mext_mul_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc105_mext_mul_seq)
    function new(string name = "cu_tc105_mext_mul_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b000;
            cu_fn_7    == `FUNCT7_MEXT;
        }) `uvm_fatal("TC105","Randomize failed")
        tx.trans_type = "TC105_MEXT_MUL";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-106 — M-EXT DIV/REM sweep
// All fn_3=0..7 with fn_7=MEXT
// Expected: Correct ALU ctrl for all 8 M-ext ops, result_src=MD
// ------------------------------------------------------------
class cu_tc106_mext_sweep_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc106_mext_sweep_seq)
    function new(string name = "cu_tc106_mext_sweep_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        // All 8 M-extension ops: MUL MULH MULHSU MULHU DIV DIVU REM REMU
        automatic string mext_names[8] = '{
            "TC106_MUL","TC106_MULH","TC106_MULHSU","TC106_MULHU",
            "TC106_DIV","TC106_DIVU","TC106_REM","TC106_REMU"
        };
        for (int f3 = 0; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_3    == f3[2:0];
                cu_fn_7    == `FUNCT7_MEXT;
            }) `uvm_fatal("TC106","Randomize failed")
            tx.trans_type = mext_names[f3];
            finish_item(tx);
        end
        `uvm_info("TC106","M-EXT sweep done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-107 — ADDI
// op_code=ITYPE, fn_3=0
// Expected: ALU_ADDI, alu_src=1, imm_src=ITYPE, reg_wr=1
// ------------------------------------------------------------
class cu_tc107_addi_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc107_addi_seq)
    function new(string name = "cu_tc107_addi_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_ITYPE;
            cu_fn_3    == 3'b000;
        }) `uvm_fatal("TC107","Randomize failed")
        tx.trans_type = "TC107_ADDI";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-108 — SRLI vs SRAI
// op_code=ITYPE, fn_3=5; fn_7=NORMAL → SRLI; fn_7=ALT → SRAI
// Expected: fn_7 correctly selects SRLI vs SRAI
// ------------------------------------------------------------
class cu_tc108_srli_srai_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc108_srli_srai_seq)
    function new(string name = "cu_tc108_srli_srai_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // SRLI
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_ITYPE;
            cu_fn_3    == 3'b101;
            cu_fn_7    == `FUNCT7_NORMAL;
        }) `uvm_fatal("TC108","SRLI randomize failed")
        tx.trans_type = "TC108_SRLI";
        finish_item(tx);

        // SRAI
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_ITYPE;
            cu_fn_3    == 3'b101;
            cu_fn_7    == `FUNCT7_ALT;
        }) `uvm_fatal("TC108","SRAI randomize failed")
        tx.trans_type = "TC108_SRAI";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-109 — All I-type ops sweep
// fn_3=0..7 with ITYPE opcode
// Expected: correct alu_ctrl per fn_3; ALU_DEFAULT on fn_3=3
// ------------------------------------------------------------
class cu_tc109_itype_sweep_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc109_itype_sweep_seq)
    function new(string name = "cu_tc109_itype_sweep_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic string itype_names[8] = '{
            "TC109_ADDI","TC109_SLLI","TC109_SLTI","TC109_SLTIU",
            "TC109_XORI","TC109_SRLI","TC109_ORI","TC109_ANDI"
        };
        for (int f3 = 0; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            // For fn_3=5: use NORMAL to get SRLI (not SRAI)
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_ITYPE;
                cu_fn_3    == f3[2:0];
                (cu_fn_3 == 3'b101) -> (cu_fn_7 == `FUNCT7_NORMAL);
            }) `uvm_fatal("TC109","Randomize failed")
            tx.trans_type = itype_names[f3];
            finish_item(tx);
        end
        `uvm_info("TC109","I-type sweep done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-110 — LB/LH/LW/LBU/LHU
// op_code=LTYPE, fn_3 = 0,1,2,4,5
// Expected: mem_r=1, reg_wr=1, result_src=MEM; correct alu_ctrl
// ------------------------------------------------------------
class cu_tc110_load_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc110_load_seq)
    function new(string name = "cu_tc110_load_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [2:0] load_f3[5] = '{3'b000,3'b001,3'b010,3'b100,3'b101};
        automatic string    load_name[5] = '{
            "TC110_LB","TC110_LH","TC110_LW","TC110_LBU","TC110_LHU"
        };
        for (int i = 0; i < 5; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LTYPE;
                cu_fn_3    == load_f3[i];
            }) `uvm_fatal("TC110","Randomize failed")
            tx.trans_type = load_name[i];
            finish_item(tx);
        end
        `uvm_info("TC110","Load seq done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-111 — SB/SH/SW
// op_code=STYPE, fn_3=0,1,2
// Expected: mem_wr=1, reg_wr=0, imm_src=STYPE
// ------------------------------------------------------------
class cu_tc111_store_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc111_store_seq)
    function new(string name = "cu_tc111_store_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [2:0] store_f3[3]  = '{3'b000, 3'b001, 3'b010};
        automatic string    store_name[3] = '{"TC111_SB","TC111_SH","TC111_SW"};
        for (int i = 0; i < 3; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3    == store_f3[i];
            }) `uvm_fatal("TC111","Randomize failed")
            tx.trans_type = store_name[i];
            finish_item(tx);
        end
        `uvm_info("TC111","Store seq done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-112 — BEQ/BNE/BLT/BGE
// op_code=BTYPE, fn_3 = 0,1,4,5
// Expected: correct alu_ctrl; alu_src=0, reg_wr=0
// ------------------------------------------------------------
class cu_tc112_branch_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc112_branch_seq)
    function new(string name = "cu_tc112_branch_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [2:0] br_f3[4]   = '{3'b000, 3'b001, 3'b100, 3'b101};
        automatic string    br_name[4] = '{
            "TC112_BEQ","TC112_BNE","TC112_BLT","TC112_BGE"
        };
        for (int i = 0; i < 4; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3    == br_f3[i];
            }) `uvm_fatal("TC112","Randomize failed")
            tx.trans_type = br_name[i];
            finish_item(tx);
        end
        `uvm_info("TC112","Branch BEQ..BGE done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-113 — BLTU / BGEU  (unsigned branches)
// op_code=BTYPE, fn_3=6,7
// Expected: ALU_BLTU/BGEU, use_rs1=use_rs2=1
// ------------------------------------------------------------
class cu_tc113_branch_u_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc113_branch_u_seq)
    function new(string name = "cu_tc113_branch_u_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [2:0] br_f3[2]   = '{3'b110, 3'b111};
        automatic string    br_name[2] = '{"TC113_BLTU","TC113_BGEU"};
        for (int i = 0; i < 2; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3    == br_f3[i];
            }) `uvm_fatal("TC113","Randomize failed")
            tx.trans_type = br_name[i];
            finish_item(tx);
        end
        `uvm_info("TC113","Unsigned branch done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-114 — LUI
// op_code=LUI
// Expected: reg_wr=1, result_src=IMM_EX, imm_src=LUI,
//           alu_src=0, use_rs1=0, use_rs2=0, mem_wr=0, mem_r=0
// ------------------------------------------------------------
class cu_tc114_lui_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc114_lui_seq)
    function new(string name = "cu_tc114_lui_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_LUI;
        }) `uvm_fatal("TC114","Randomize failed")
        tx.trans_type = "TC114_LUI";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-115 — AUIPC
// op_code=AUIPC
// Expected: reg_wr=1, result_src=TARGET, imm_src=AUIPC
// ------------------------------------------------------------
class cu_tc115_auipc_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc115_auipc_seq)
    function new(string name = "cu_tc115_auipc_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_AUIPC;
        }) `uvm_fatal("TC115","Randomize failed")
        tx.trans_type = "TC115_AUIPC";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-116 — JAL
// op_code=JAL
// Expected: reg_wr=1, result_src=NEXT_ADDR, imm_src=JAL
// ------------------------------------------------------------
class cu_tc116_jal_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc116_jal_seq)
    function new(string name = "cu_tc116_jal_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_JAL;
        }) `uvm_fatal("TC116","Randomize failed")
        tx.trans_type = "TC116_JAL";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-117 — JALR fn_3=0
// op_code=JALR, fn_3=0
// Expected: reg_wr=1, alu_src=1, use_rs1=1,
//           alu_ctrl=ALU_JALR, result_src=NEXT_ADDR
// ------------------------------------------------------------
class cu_tc117_jalr_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc117_jalr_seq)
    function new(string name = "cu_tc117_jalr_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_JALR;
            cu_fn_3    == 3'b000;
        }) `uvm_fatal("TC117","Randomize failed")
        tx.trans_type = "TC117_JALR";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-118 — op_code_id passthrough
// Any valid op_code × 5 cycles
// Expected: op_code_id == op_code every cycle
// ------------------------------------------------------------
class cu_tc118_opcode_id_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc118_opcode_id_seq)
    function new(string name = "cu_tc118_opcode_id_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [6:0] all_opc[9] = '{
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
            `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
        };
        // 5 cycles per opcode as specified
        foreach (all_opc[i]) begin
            repeat (5) begin
                tx = cu_seq_item::type_id::create("tx");
                start_item(tx);
                if (!tx.randomize() with {
                    cu_op_code == all_opc[i];
                }) `uvm_fatal("TC118","Randomize failed")
                tx.trans_type = "TC118_OPC_ID";
                finish_item(tx);
            end
        end
        `uvm_info("TC118","op_code_id passthrough done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-119 — fn_3_id passthrough
// R/I/L/S/B/JALR types with varying fn_3
// Expected: fn_3_id == fn_3 stable every cycle
// ------------------------------------------------------------
class cu_tc119_fn3_id_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc119_fn3_id_seq)
    function new(string name = "cu_tc119_fn3_id_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        // Opcodes that use fn_3 per spec Section 1.3
        automatic bit [6:0] fn3_opc[6] = '{
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JALR
        };
        foreach (fn3_opc[i]) begin
   	     for (int f3 = 0; f3 <= 7; f3++) begin

       		 if ((fn3_opc[i] == `OPCODE_JALR) && (f3 != 0))
           		 continue;

       		 tx = cu_seq_item::type_id::create("tx");
       		 start_item(tx);

       		 if (!tx.randomize() with {
           		 cu_op_code == fn3_opc[i];
           		 cu_fn_3    == f3[2:0];
       		 }) `uvm_fatal("TC119","Randomize failed")

        	 tx.trans_type = "TC119_FN3_ID";
       		 finish_item(tx);
       	     end
	end
        `uvm_info("TC119","fn_3_id passthrough done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-120 — mem_wr + mem_r mutex
// All 9 instruction types
// Expected: mem_wr & mem_r never simultaneously HIGH (A-02)
// ------------------------------------------------------------
class cu_tc120_mem_mutex_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc120_mem_mutex_seq)
    function new(string name = "cu_tc120_mem_mutex_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [6:0] all_opc[9] = '{
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
            `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
        };
        foreach (all_opc[i]) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == all_opc[i];
            }) `uvm_fatal("TC120","Randomize failed")
            tx.trans_type = "TC120_MEM_MUTEX";
            finish_item(tx);
        end
        `uvm_info("TC120","mem_wr+mem_r mutex check done", UVM_LOW)
    endtask

endclass


// ============================================================
// ══ RANDOM TEST CASES ═══════════════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-201 — Full random op_code sweep
// Randomize all 7-bit op_code values uniformly; 5000 vectors
// Expected: DUT matches golden for valid; defaults for illegal
// ------------------------------------------------------------
class cu_tc201_full_random_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc201_full_random_seq)
    function new(string name = "cu_tc201_full_random_seq");
        super.new(name);
        num_tx = 500;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            // Disable valid_opcode constraint — allow full 7-bit range
            tx.c_valid_opcode.constraint_mode(0);
            tx.c_rtype_funct7.constraint_mode(0);
            tx.c_jalr_fn3.constraint_mode(0);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("TC201","Randomize failed")
            tx.trans_type = "TC201_FULL_RAND";
            finish_item(tx);
        end
        `uvm_info("TC201",
            $sformatf("Full random done — %0d vectors", num_tx), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-202 — Full random fn_3/fn_7 sweep (R-TYPE fixed)
// Fix op_code=R-TYPE; randomize fn_3[2:0] and fn_7[6:0]
// 2000 vectors; all known fn_3/fn_7 combos hit at least once
// ------------------------------------------------------------
class cu_tc202_rtype_random_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc202_rtype_random_seq)
    function new(string name = "cu_tc202_rtype_random_seq");
        super.new(name);
        num_tx = 200;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            // Allow any fn_7 — hits defined and undefined combos
            tx.c_rtype_funct7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
            }) `uvm_fatal("TC202","Randomize failed")
            tx.trans_type = "TC202_RTYPE_RAND";
            finish_item(tx);
        end
        `uvm_info("TC202",
            $sformatf("R-TYPE random done — %0d vectors", num_tx), UVM_LOW)
    endtask

endclass


// ============================================================
// ══ CONSTRAINED RANDOM TEST CASES ═══════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-301 — Weighted opcode distribution
// Valid opcodes; R-type+I-type at 30% each; 10k vectors
// Expected: all 9 instruction types exercised; coverage closed
// ------------------------------------------------------------
class cu_tc301_weighted_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc301_weighted_seq)
    function new(string name = "cu_tc301_weighted_seq");
        super.new(name);
        num_tx = 1000;
    endfunction

    task body();
        cu_seq_item tx;
        int rtype_count  = 0;
        int itype_count  = 0;
        int other_count  = 0;
        // Target: R=30%, I=30%, remaining 7 opcodes share 40%
        int rtype_target = num_tx * 3 / 10;
        int itype_target = num_tx * 3 / 10;
        int other_target = num_tx - rtype_target - itype_target;

        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);

            if (rtype_count < rtype_target) begin
                if (!tx.randomize() with {
                    cu_op_code == `OPCODE_RTYPE;
                }) `uvm_fatal("TC301","RTYPE randomize failed")
                rtype_count++;
            end
            else if (itype_count < itype_target) begin
                if (!tx.randomize() with {
                    cu_op_code == `OPCODE_ITYPE;
                }) `uvm_fatal("TC301","ITYPE randomize failed")
                itype_count++;
            end
            else begin
                if (!tx.randomize() with {
                    cu_op_code inside {
                        `OPCODE_LTYPE, `OPCODE_STYPE, `OPCODE_BTYPE,
                        `OPCODE_JAL,   `OPCODE_JALR,  `OPCODE_LUI,
                        `OPCODE_AUIPC
                    };
                }) `uvm_fatal("TC301","OTHER randomize failed")
                other_count++;
            end

            tx.trans_type = "TC301_WEIGHTED";
            finish_item(tx);
        end
        `uvm_info("TC301",
            $sformatf("Weighted done: RTYPE=%0d ITYPE=%0d OTHER=%0d",
                       rtype_count, itype_count, other_count), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-302 — M-extension focus
// op_code=R-TYPE, fn_7=MEXT; random fn_3
// Expected: all 8 M-ext ops decoded; result_src=MD every tx
// ------------------------------------------------------------
class cu_tc302_mext_focus_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc302_mext_focus_seq)
    function new(string name = "cu_tc302_mext_focus_seq");
        super.new(name);
        num_tx = 200;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_7    == `FUNCT7_MEXT;
                // fn_3 fully random → covers all 8 M-ext ops
            }) `uvm_fatal("TC302","Randomize failed")
            tx.trans_type = "TC302_MEXT_FOCUS";
            finish_item(tx);
        end
        `uvm_info("TC302",
            $sformatf("M-ext focus done — %0d tx", num_tx), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-303 — Load/Store pairing
// Alternating LTYPE then STYPE every 2 cycles; 500 pairs
// Expected: mem_r and mem_wr alternate; mutex never violated
// ------------------------------------------------------------
class cu_tc303_ls_pair_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_pairs;

    `uvm_object_utils(cu_tc303_ls_pair_seq)
    function new(string name = "cu_tc303_ls_pair_seq");
        super.new(name);
        num_pairs = 500;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_pairs) begin
            // Load
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LTYPE;
                cu_fn_3 inside {3'b000, 3'b001, 3'b010, 3'b100, 3'b101};
            }) `uvm_fatal("TC303","Load randomize failed")
            tx.trans_type = "TC303_LOAD";
            finish_item(tx);

            // Store — back-to-back
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3 inside {3'b000, 3'b001, 3'b010};
            }) `uvm_fatal("TC303","Store randomize failed")
            tx.trans_type = "TC303_STORE";
            finish_item(tx);
        end
        `uvm_info("TC303",
            $sformatf("L/S pairing done — %0d pairs", num_pairs), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-304 — Branch type coverage
// op_code=BTYPE; random fn_3 equal weight; 500 vectors
// Expected: all 6 branch alu_ctrl values exercised
// ------------------------------------------------------------
class cu_tc304_branch_cov_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc304_branch_cov_seq)
    function new(string name = "cu_tc304_branch_cov_seq");
        super.new(name);
        num_tx = 100;
    endfunction

    task body();
    cu_seq_item tx;

    // ✅ EXISTING LOGIC (KEEP)
    automatic bit [2:0] br_f3[6] = '{
        3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111
    };

    for (int i = 0; i < num_tx; i++) begin
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_BTYPE;
            cu_fn_3    == br_f3[i % 6];
        }) `uvm_fatal("TC304","Randomize failed")
        tx.trans_type = "TC304_BRANCH_COV";
        finish_item(tx);
    end

    // 🔥 ADD THIS BLOCK (CRITICAL)

    // Cover all opcodes + all combinations
    repeat (200) begin
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);

        tx.cu_op_code = $urandom_range(0, 127);
        tx.cu_fn_3    = $urandom_range(0, 7);
        tx.cu_fn_7    = $urandom_range(0, 127);

        tx.trans_type = "TC304_FULL_BRANCH";
        finish_item(tx);
    end

    // 🔥 FORCE DEFAULT CASE (VERY IMPORTANT)
    tx = cu_seq_item::type_id::create("tx");
    start_item(tx);

    tx.cu_op_code = 7'b1111111; // invalid opcode
    tx.cu_fn_3    = 3'b111;
    tx.cu_fn_7    = 7'b1111111;

    tx.trans_type = "TC304_DEFAULT_CASE";
    finish_item(tx);

    `uvm_info("TC304",
        $sformatf("Branch coverage boosted — %0d tx", num_tx), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-305 — JALR with fn_3 != 0
// op_code=JALR; fn_3 != 0 (RTL has no decode for these)
// Expected: all outputs default (reg_wr=0, alu_src=0 etc.)
// ------------------------------------------------------------
class cu_tc305_jalr_fn3_nr0_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc305_jalr_fn3_nr0_seq)
    function new(string name = "cu_tc305_jalr_fn3_nr0_seq");
        super.new(name);
        num_tx = 200;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            // Disable jalr_fn3 constraint so fn_3 != 0 is allowed
            tx.c_jalr_fn3.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3    != 3'b000;
            }) `uvm_fatal("TC305","Randomize failed")
            tx.trans_type = "TC305_JALR_NO_F3";
            finish_item(tx);
        end
        `uvm_info("TC305",
            $sformatf("JALR fn_3!=0 done — %0d tx", num_tx), UVM_LOW)
    endtask

endclass


// ============================================================
// ══ CORNER CASE TEST CASES ══════════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-401 — All-zero inputs
// op_code=7'h00, fn_3=3'h0, fn_7=7'h00
// Expected: all outputs default/safe; no X; mem/reg=0
// ------------------------------------------------------------
class cu_tc401_allzero_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc401_allzero_seq)
    function new(string name = "cu_tc401_allzero_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_valid_opcode.constraint_mode(0);
        tx.c_rtype_funct7.constraint_mode(0);
        tx.c_jalr_fn3.constraint_mode(0);
        tx.c_itype_shift_fn7.constraint_mode(0);
        if (!tx.randomize() with {
            cu_op_code == 7'h00;
            cu_fn_3    == 3'h0;
            cu_fn_7    == 7'h00;
        }) `uvm_fatal("TC401","Randomize failed")
        tx.trans_type = "TC401_ALLZERO";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-402 — All-ones inputs
// op_code=7'h7F, fn_3=3'h7, fn_7=7'h7F
// Expected: ALU_DEFAULT; mem_wr=mem_r=reg_wr=0; no X
// ------------------------------------------------------------
class cu_tc402_allones_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc402_allones_seq)
    function new(string name = "cu_tc402_allones_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_valid_opcode.constraint_mode(0);
        tx.c_rtype_funct7.constraint_mode(0);
        tx.c_jalr_fn3.constraint_mode(0);
        tx.c_itype_shift_fn7.constraint_mode(0);
        if (!tx.randomize() with {
            cu_op_code == 7'h7F;
            cu_fn_3    == 3'h7;
            cu_fn_7    == 7'h7F;
        }) `uvm_fatal("TC402","Randomize failed")
        tx.trans_type = "TC402_ALLONES";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-403 — Max valid opcode sequence
// Drive every valid opcode once in sequence
// Expected: each decodes to its correct unique control vector
// ------------------------------------------------------------
class cu_tc403_opcode_sweep_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc403_opcode_sweep_seq)
    function new(string name = "cu_tc403_opcode_sweep_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [6:0] all_opc[9] = '{
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
            `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
        };
        foreach (all_opc[i]) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == all_opc[i];
            }) `uvm_fatal("TC403","Randomize failed")
            tx.trans_type = $sformatf("TC403_OPC_0x%02h", all_opc[i]);
            finish_item(tx);
        end
        `uvm_info("TC403","Max valid opcode sweep done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-404 — Simultaneous extreme (REMU edge case)
// op_code=RTYPE, fn_3=7, fn_7=MEXT  (REMU — highest fn_3+MEXT)
// Expected: ALU_REMU, result_src=MD, reg_wr=1
// ------------------------------------------------------------
class cu_tc404_remu_edge_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc404_remu_edge_seq)
    function new(string name = "cu_tc404_remu_edge_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_3    == 3'b111;
            cu_fn_7    == `FUNCT7_MEXT;
        }) `uvm_fatal("TC404","Randomize failed")
        tx.trans_type = "TC404_REMU_EDGE";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-405 — JALR fn_3 boundary
// fn_3=0: full JALR decode; fn_3=1: all outputs must default
// Expected: no spurious reg_wr on fn_3=1
// ------------------------------------------------------------
class cu_tc405_jalr_boundary_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc405_jalr_boundary_seq)
    function new(string name = "cu_tc405_jalr_boundary_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // fn_3=0 → full JALR decode
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_JALR;
            cu_fn_3    == 3'b000;
        }) `uvm_fatal("TC405","fn3=0 randomize failed")
        tx.trans_type = "TC405_JALR_FN3_0";
        finish_item(tx);

        // fn_3=1 → default outputs (boundary: just 1 above valid)
        tx = cu_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_jalr_fn3.constraint_mode(0);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_JALR;
            cu_fn_3    == 3'b001;
        }) `uvm_fatal("TC405","fn3=1 randomize failed")
        tx.trans_type = "TC405_JALR_FN3_1";
        finish_item(tx);
    endtask

endclass


// ------------------------------------------------------------
// TC-406 — Store with use_rs2
// op_code=STYPE, all fn_3 values
// Expected: use_rs2=1 on all store variants
// ------------------------------------------------------------
class cu_tc406_store_use_rs2_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc406_store_use_rs2_seq)
    function new(string name = "cu_tc406_store_use_rs2_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        // All valid store fn_3 values: SB=000, SH=001, SW=010
        for (int f3 = 0; f3 <= 2; f3++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3    == f3[2:0];
            }) `uvm_fatal("TC406","Randomize failed")
            tx.trans_type = $sformatf("TC406_STORE_F3%0d", f3);
            finish_item(tx);
        end
        `uvm_info("TC406","Store use_rs2 done", UVM_LOW)
    endtask

endclass


// ============================================================
// ══ ERROR / ILLEGAL INPUT CASES ═════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-501 — Illegal opcode sweep
// All op_code values NOT in the 9 valid ones
// Expected: all outputs remain at default; no latching
// ------------------------------------------------------------
class cu_tc501_illegal_opc_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc501_illegal_opc_seq)
    function new(string name = "cu_tc501_illegal_opc_seq");
        super.new(name);
        num_tx = 100;
    endfunction

    task body();
        cu_seq_item tx;

        // Fixed illegal opcodes that span the undefined space
        automatic bit [6:0] illegal_opc[16] = '{
            7'h01, 7'h02, 7'h03, 7'h04,
            7'h08, 7'h09, 7'h0A, 7'h0B,
            7'h10, 7'h20, 7'h30, 7'h40,
            7'h5F, 7'h6F & 7'h1,           // near-valid
            7'h7D, 7'h7E
        };

        // Fixed sweep first
        foreach (illegal_opc[i]) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_valid_opcode.constraint_mode(0);
            tx.c_rtype_funct7.constraint_mode(0);
            tx.c_jalr_fn3.constraint_mode(0);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == illegal_opc[i];
            }) `uvm_fatal("TC501","Fixed illegal randomize failed")
            tx.trans_type = $sformatf("TC501_ILL_0x%02h", illegal_opc[i]);
            finish_item(tx);
        end

        // Random illegal sweep
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_valid_opcode.constraint_mode(0);
            tx.c_rtype_funct7.constraint_mode(0);
            tx.c_jalr_fn3.constraint_mode(0);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize() with {
                // All 128 - 9 valid = 119 illegal opcodes
                !(cu_op_code inside {
                    `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                    `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
                    `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
                });
            }) `uvm_fatal("TC501","Random illegal randomize failed")
            tx.trans_type = "TC501_ILL_RAND";
            finish_item(tx);
        end
        `uvm_info("TC501","Illegal opcode sweep done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-502 — Undefined fn_3 for R-type
// op_code=R-TYPE with fn_7 outside NORMAL/ALT/MEXT (hits inner default)
// NOTE: R-type fn_3 covers 0-7 — "undefined fn_3" per plan means
//       undefined fn_7 causing the inner else to fire
// Expected: ALU_DEFAULT; no unintended reg write
// ------------------------------------------------------------
class cu_tc502_undef_fn3_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc502_undef_fn3_seq)
    function new(string name = "cu_tc502_undef_fn3_seq");
        super.new(name);
        num_tx = 50;
    endfunction

    task body();
        cu_seq_item tx;
        // Sweep all fn_3 with an undefined fn_7 to force inner default
        for (int f3 = 0; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_rtype_funct7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_3    == f3[2:0];
                // fn_7 is not NORMAL, ALT, or MEXT — forces inner default
                cu_fn_7 != `FUNCT7_NORMAL;
                cu_fn_7 != `FUNCT7_ALT;
                cu_fn_7 != `FUNCT7_MEXT;
            }) `uvm_fatal("TC502","Fixed randomize failed")
            tx.trans_type = $sformatf("TC502_UNDEF_F3_%0d", f3);
            finish_item(tx);
        end
        // Additional random
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_rtype_funct7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_7 != `FUNCT7_NORMAL;
                cu_fn_7 != `FUNCT7_ALT;
                cu_fn_7 != `FUNCT7_MEXT;
            }) `uvm_fatal("TC502","Random randomize failed")
            tx.trans_type = "TC502_UNDEF_FN7";
            finish_item(tx);
        end
        `uvm_info("TC502","Undef fn_3 sweep done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-503 — JALR with fn_3 = 1,2,3,4,5,6,7
// All fn_3 values where RTL has no decode (only fn_3=0 is valid)
// Expected: all outputs remain at default; reg_wr=0, alu_src=0
// ------------------------------------------------------------
class cu_tc503_jalr_bad_fn3_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc503_jalr_bad_fn3_seq)
    function new(string name = "cu_tc503_jalr_bad_fn3_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
        // All 7 invalid fn_3 values for JALR (all except 0)
        for (int f3 = 1; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_jalr_fn3.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3    == f3[2:0];
            }) `uvm_fatal("TC503","Randomize failed")
            tx.trans_type = $sformatf("TC503_JALR_F3_%0d", f3);
            finish_item(tx);
        end
        `uvm_info("TC503","JALR bad fn_3 done", UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-504 — Undefined fn_7 for I-type fn_3=5
// op_code=ITYPE, fn_3=5, fn_7 ∉ {NORMAL, ALT}
// Expected: ALU_DEFAULT selected by the else branch
// ------------------------------------------------------------
class cu_tc504_itype_bad_fn7_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc504_itype_bad_fn7_seq)
    function new(string name = "cu_tc504_itype_bad_fn7_seq");
        super.new(name);
        num_tx = 50;
    endfunction

    task body();
        cu_seq_item tx;

        // Fixed undefined fn_7 values
        automatic bit [6:0] bad_fn7[6] = '{
            7'h02, 7'h03, 7'h04, 7'h7E, 7'h3F, 7'h55
        };
        foreach (bad_fn7[i]) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_ITYPE;
                cu_fn_3    == 3'b101;
                cu_fn_7    == bad_fn7[i];
            }) `uvm_fatal("TC504","Fixed randomize failed")
            tx.trans_type = $sformatf("TC504_ITYPE_BFN7_0x%02h", bad_fn7[i]);
            finish_item(tx);
        end

        // Random sweep
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_ITYPE;
                cu_fn_3    == 3'b101;
                cu_fn_7 != `FUNCT7_NORMAL;
                cu_fn_7 != `FUNCT7_ALT;
            }) `uvm_fatal("TC504","Random randomize failed")
            tx.trans_type = "TC504_ITYPE_RAND_BFN7";
            finish_item(tx);
        end
        `uvm_info("TC504","I-type undefined fn7 done", UVM_LOW)
    endtask

endclass


// ============================================================
// ══ STRESS / BACK-TO-BACK SCENARIOS ═════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-601 — Back-to-back opcode toggling
// Toggle op_code every cycle through all 9 types for 1000 cycles
// Expected: no glitch; each cycle decodes correctly
// ------------------------------------------------------------
class cu_tc601_b2b_toggle_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_cycles;

    `uvm_object_utils(cu_tc601_b2b_toggle_seq)
    function new(string name = "cu_tc601_b2b_toggle_seq");
        super.new(name);
        num_cycles = 1000;
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [6:0] all_opc[9] = '{
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
            `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
        };
        for (int i = 0; i < num_cycles; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == all_opc[i % 9];
            }) `uvm_fatal("TC601","Randomize failed")
            tx.trans_type = "TC601_B2B_TOGGLE";
            finish_item(tx);
        end
        `uvm_info("TC601",
            $sformatf("B2B toggle done — %0d cycles", num_cycles), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-602 — Rapid fn_3/fn_7 sweep
// Fix op_code=R-TYPE; rotate fn_3 0-7 and fn_7 defined values
// every cycle for 5000 cycles
// Expected: continuous correct decode; result_src alternates
// ------------------------------------------------------------
class cu_tc602_rtype_sweep_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_cycles;

    `uvm_object_utils(cu_tc602_rtype_sweep_seq)
    function new(string name = "cu_tc602_rtype_sweep_seq");
        super.new(name);
        num_cycles = 5000;
    endfunction

    task body();
        cu_seq_item tx;
        automatic bit [6:0] fn7_vals[3] = '{
            `FUNCT7_NORMAL, `FUNCT7_ALT, `FUNCT7_MEXT
        };
        for (int i = 0; i < num_cycles; i++) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_3    == 3'(i % 8);
                cu_fn_7    == fn7_vals[i % 3];
            }) `uvm_fatal("TC602","Randomize failed")
            tx.trans_type = "TC602_RTYPE_SWEEP";
            finish_item(tx);
        end
        `uvm_info("TC602",
            $sformatf("R-TYPE sweep done — %0d cycles", num_cycles), UVM_LOW)
    endtask

endclass


// ------------------------------------------------------------
// TC-603 — Maximum duration random
// 100k random legal vectors with scoreboard enabled
// Expected: 0 mismatches; toggle coverage goal met
// ------------------------------------------------------------
class cu_tc603_max_random_seq extends riscv_base_sequence #(cu_seq_item);

    int unsigned num_tx;

    `uvm_object_utils(cu_tc603_max_random_seq)
    function new(string name = "cu_tc603_max_random_seq");
        super.new(name);
        num_tx = 100000;
    endfunction

    task body();
        cu_seq_item tx;
        repeat (num_tx) begin
            tx = cu_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize())
                `uvm_fatal("TC603","Randomize failed")
            tx.trans_type = "TC603_MAX_RAND";
            finish_item(tx);
        end
        `uvm_info("TC603",
            $sformatf("Max duration random done — %0d tx", num_tx), UVM_LOW)
    endtask

endclass

class cu_tc999_cov_closure_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc999_cov_closure_seq)
    function new(string name = "cu_tc999_cov_closure_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // R-TYPE invalid fn_7
        for (int f3 = 0; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create($sformatf("rt_bad_%0d", f3));
            start_item(tx);
            tx.c_rtype_funct7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_3    == f3[2:0];
                cu_fn_7 != `FUNCT7_NORMAL;
                cu_fn_7 != `FUNCT7_ALT;
                cu_fn_7 != `FUNCT7_MEXT;
            }) `uvm_fatal("TC999","RTYPE invalid fn7 failed")
            tx.trans_type = "TC999_RTYPE_BAD_FN7";
            finish_item(tx);
        end

        // I-TYPE invalid shift fn_7
        tx = cu_seq_item::type_id::create("itype_bad_shift");
        start_item(tx);
        tx.c_itype_shift_fn7.constraint_mode(0);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_ITYPE;
            cu_fn_3    == 3'b101;
            cu_fn_7 != `FUNCT7_NORMAL;
            cu_fn_7 != `FUNCT7_ALT;
        }) `uvm_fatal("TC999","ITYPE invalid shift fn7 failed")
        tx.trans_type = "TC999_ITYPE_BAD_FN7";
        finish_item(tx);

        // LOAD invalid fn_3
        
        tx = cu_seq_item::type_id::create("load_bad_3");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_LTYPE;
            cu_fn_3    == 3'b011;
        }) `uvm_fatal("TC999","LOAD bad fn3=3 failed")
        tx.trans_type = "TC999_LOAD_BAD_FN3";
        finish_item(tx);

        tx = cu_seq_item::type_id::create("load_bad_6");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_LTYPE;
            cu_fn_3    == 3'b110;
        }) `uvm_fatal("TC999","LOAD bad fn3=6 failed")
        tx.trans_type = "TC999_LOAD_BAD_FN3";
        finish_item(tx);

        tx = cu_seq_item::type_id::create("load_bad_7");
        start_item(tx);
        if (!tx.randomize() with {
            cu_op_code == `OPCODE_LTYPE;
            cu_fn_3    == 3'b111;
        }) `uvm_fatal("TC999","LOAD bad fn3=7 failed")
        tx.trans_type = "TC999_LOAD_BAD_FN3";
        finish_item(tx);

        // STORE invalid fn_3
        for (int f3 = 3; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create($sformatf("store_bad_%0d", f3));
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3    == f3[2:0];
            }) `uvm_fatal("TC999","STORE bad fn3 failed")
            tx.trans_type = "TC999_STORE_BAD_FN3";
            finish_item(tx);
        end

        // BRANCH invalid fn_3
        for (int f3 = 2; f3 <= 3; f3++) begin
            tx = cu_seq_item::type_id::create($sformatf("branch_bad_%0d", f3));
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3    == f3[2:0];
            }) `uvm_fatal("TC999","BRANCH bad fn3 failed")
            tx.trans_type = "TC999_BRANCH_BAD_FN3";
            finish_item(tx);
        end

        // JALR invalid fn_3
        for (int f3 = 1; f3 <= 7; f3++) begin
            tx = cu_seq_item::type_id::create($sformatf("jalr_bad_%0d", f3));
            start_item(tx);
            tx.c_jalr_fn3.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3    == f3[2:0];
            }) `uvm_fatal("TC999","JALR bad fn3 failed")
            tx.trans_type = "TC999_JALR_BAD_FN3";
            finish_item(tx);
        end

        // Extra assertion-closing legal cases
        repeat (5) begin
            tx = cu_seq_item::type_id::create("jalr_good");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3    == 3'b000;
            }) `uvm_fatal("TC999","JALR good failed")
            tx.trans_type = "TC999_JALR_GOOD";
            finish_item(tx);
        end

        repeat (5) begin
            tx = cu_seq_item::type_id::create("lui_good");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LUI;
            }) `uvm_fatal("TC999","LUI failed")
            tx.trans_type = "TC999_LUI_GOOD";
            finish_item(tx);
        end

        repeat (5) begin
            tx = cu_seq_item::type_id::create("auipc_good");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_AUIPC;
            }) `uvm_fatal("TC999","AUIPC failed")
            tx.trans_type = "TC999_AUIPC_GOOD";
            finish_item(tx);
        end

        `uvm_info("TC999","Coverage closure sequence done", UVM_LOW)
    endtask

endclass


class cu_tc998_assert_closure_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc998_assert_closure_seq)
    function new(string name = "cu_tc998_assert_closure_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // STORE
        repeat (20) begin
            tx = cu_seq_item::type_id::create("st");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3 inside {3'b000,3'b001,3'b010};
            }) `uvm_fatal("TC998","STORE failed")
            tx.trans_type = "TC998_STORE";
            finish_item(tx);
        end

        // BRANCH
        repeat (20) begin
            tx = cu_seq_item::type_id::create("br");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3 inside {3'b000,3'b001,3'b100,3'b101,3'b110,3'b111};
            }) `uvm_fatal("TC998","BRANCH failed")
            tx.trans_type = "TC998_BRANCH";
            finish_item(tx);
        end

        // MEXT
        repeat (20) begin
            tx = cu_seq_item::type_id::create("mext");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_7    == `FUNCT7_MEXT;
            }) `uvm_fatal("TC998","MEXT failed")
            tx.trans_type = "TC998_MEXT";
            finish_item(tx);
        end

        // JAL
        repeat (20) begin
            tx = cu_seq_item::type_id::create("jal");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JAL;
            }) `uvm_fatal("TC998","JAL failed")
            tx.trans_type = "TC998_JAL";
            finish_item(tx);
        end

        // JALR valid
        repeat (20) begin
            tx = cu_seq_item::type_id::create("jalr");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3    == 3'b000;
            }) `uvm_fatal("TC998","JALR failed")
            tx.trans_type = "TC998_JALR";
            finish_item(tx);
        end

        // LUI
        repeat (20) begin
            tx = cu_seq_item::type_id::create("lui");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LUI;
            }) `uvm_fatal("TC998","LUI failed")
            tx.trans_type = "TC998_LUI";
            finish_item(tx);
        end

        // AUIPC
        repeat (20) begin
            tx = cu_seq_item::type_id::create("auipc");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_AUIPC;
            }) `uvm_fatal("TC998","AUIPC failed")
            tx.trans_type = "TC998_AUIPC";
            finish_item(tx);
        end

        // ILLEGAL
        repeat (20) begin
            tx = cu_seq_item::type_id::create("ill");
            start_item(tx);
            tx.c_valid_opcode.constraint_mode(0);
            tx.c_rtype_funct7.constraint_mode(0);
            tx.c_jalr_fn3.constraint_mode(0);
            tx.c_itype_shift_fn7.constraint_mode(0);
            if (!tx.randomize() with {
                !(cu_op_code inside {
                    `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                    `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
                    `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
                });
            }) `uvm_fatal("TC998","ILLEGAL failed")
            tx.trans_type = "TC998_ILLEGAL";
            finish_item(tx);
        end

        `uvm_info("TC998","Assertion closure sequence done", UVM_LOW)
    endtask
endclass

class cu_tc1000_else_closure_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc1000_else_closure_seq)

    function new(string name="cu_tc1000_else_closure_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;
	int f3_list [3] = '{3,6,7};
        // R-TYPE invalid fn3 + fn7
        for (int i=0; i<10; i++) begin
            tx = cu_seq_item::type_id::create("rt_else");
            start_item(tx);
            tx.c_rtype_funct7.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_RTYPE;
                cu_fn_3 inside {3'b011,3'b111};
                !(cu_fn_7 inside {`FUNCT7_NORMAL, `FUNCT7_ALT, `FUNCT7_MEXT});
            }) `uvm_fatal("TC1000","RT ELSE fail")
            finish_item(tx);
        end

        // LOAD invalid fn3
        

        for (int i = 0; i < 3; i++) begin
    		int f3 = f3_list[i];

    		tx = cu_seq_item::type_id::create("ld_else");
    		start_item(tx);
    		if (!tx.randomize() with {
        		cu_op_code == `OPCODE_LTYPE;
        		cu_fn_3 == f3;
    			}) `uvm_fatal("TC1000","LD ELSE fail")
    			finish_item(tx);
        end

        // STORE invalid fn3
        for (int f3=3; f3<=7; f3++) begin
            tx = cu_seq_item::type_id::create("st_else");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3 == f3;
            }) `uvm_fatal("TC1000","ST ELSE fail")
            finish_item(tx);
        end

        // BRANCH invalid fn3
        for (int f3=2; f3<=3; f3++) begin
            tx = cu_seq_item::type_id::create("br_else");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3 == f3;
            }) `uvm_fatal("TC1000","BR ELSE fail")
            finish_item(tx);
        end

        // JALR invalid fn3
        for (int f3=1; f3<=7; f3++) begin
            tx = cu_seq_item::type_id::create("jalr_else");
            start_item(tx);
	    tx.c_jalr_fn3.constraint_mode(0);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_JALR;
                cu_fn_3 == f3;
            }) `uvm_fatal("TC1000","JALR ELSE fail")
            finish_item(tx);
        end

    endtask
endclass




class cu_tc_final_assert_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_tc_final_assert_seq)

    function new(string name="cu_tc_final_assert_seq");
        super.new(name);
    endfunction

    task body();
        cu_seq_item tx;

        // A07 MEXT
        tx = cu_seq_item::type_id::create("mext");
        start_item(tx);
        tx.c_rtype_funct7.constraint_mode(0);
        tx.c_valid_opcode.constraint_mode(0);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_7    == `FUNCT7_MEXT;
        });
        finish_item(tx);

        // A08 NORMAL
        tx = cu_seq_item::type_id::create("rtype_norm");
        start_item(tx);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_7    == `FUNCT7_NORMAL;
        });
        finish_item(tx);

        // A08 ALT
        tx = cu_seq_item::type_id::create("rtype_alt");
        start_item(tx);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_RTYPE;
            cu_fn_7    == `FUNCT7_ALT;
        });
        finish_item(tx);

        // A11 JALR fn3=0
        tx = cu_seq_item::type_id::create("jalr");
        start_item(tx);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_JALR;
            cu_fn_3    == 3'b000;
        });
        finish_item(tx);

        // A12 LUI
        tx = cu_seq_item::type_id::create("lui");
        start_item(tx);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_LUI;
        });
        finish_item(tx);

        // A13 AUIPC
        tx = cu_seq_item::type_id::create("auipc");
        start_item(tx);
        assert(tx.randomize() with {
            cu_op_code == `OPCODE_AUIPC;
        });
        finish_item(tx);

        // A15 illegal opcode
        tx = cu_seq_item::type_id::create("illegal");
        start_item(tx);
        tx.c_valid_opcode.constraint_mode(0);
        assert(tx.randomize() with {
            !(cu_op_code inside {
                `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
                `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
            });
        });
        finish_item(tx);

    endtask
endclass

// ============================================================
// ══ REGRESSION SEQUENCE ═════════════════════════════════════
// Runs ALL test cases from the verification plan in order:
//   1. Sanity  (TC-001)
//   2. Directed (TC-101..TC-120)
//   3. Random   (TC-201..TC-202)
//   4. Constrained Random (TC-301..TC-305)
//   5. Corner Cases (TC-401..TC-406)
//   6. Error/Illegal (TC-501..TC-504)
//   7. Stress (TC-601..TC-603)
// ============================================================
class cu_regression_seq extends riscv_base_sequence #(cu_seq_item);

    `uvm_object_utils(cu_regression_seq)
    function new(string name = "cu_regression_seq");
        super.new(name);
    endfunction

    // Macro to instantiate, create, and run any sequence cleanly
    `define RUN_SEQ(SEQ_T, NAME) \
        begin \
            SEQ_T s; \
            s = SEQ_T::type_id::create(NAME); \
            s.start(m_sequencer); \
        end

    task body();

        `uvm_info("CU_REGR","═══ SANITY ═══", UVM_LOW)
        `RUN_SEQ(cu_sanity_seq, "sanity")

        `uvm_info("CU_REGR","═══ DIRECTED ═══", UVM_LOW)
        `RUN_SEQ(cu_tc101_rtype_add_seq,     "tc101")
        `RUN_SEQ(cu_tc102_rtype_sub_seq,     "tc102")
        `RUN_SEQ(cu_tc103_rtype_sll_seq,     "tc103")
        `RUN_SEQ(cu_tc104_rtype_srl_sra_seq, "tc104")
        `RUN_SEQ(cu_tc105_mext_mul_seq,      "tc105")
        `RUN_SEQ(cu_tc106_mext_sweep_seq,    "tc106")
        `RUN_SEQ(cu_tc107_addi_seq,          "tc107")
        `RUN_SEQ(cu_tc108_srli_srai_seq,     "tc108")
        `RUN_SEQ(cu_tc109_itype_sweep_seq,   "tc109")
        `RUN_SEQ(cu_tc110_load_seq,          "tc110")
        `RUN_SEQ(cu_tc111_store_seq,         "tc111")
        `RUN_SEQ(cu_tc112_branch_seq,        "tc112")
        `RUN_SEQ(cu_tc113_branch_u_seq,      "tc113")
        `RUN_SEQ(cu_tc114_lui_seq,           "tc114")
        `RUN_SEQ(cu_tc115_auipc_seq,         "tc115")
        `RUN_SEQ(cu_tc116_jal_seq,           "tc116")
        `RUN_SEQ(cu_tc117_jalr_seq,          "tc117")
        `RUN_SEQ(cu_tc118_opcode_id_seq,     "tc118")
        `RUN_SEQ(cu_tc119_fn3_id_seq,        "tc119")
        `RUN_SEQ(cu_tc120_mem_mutex_seq,     "tc120")
        `uvm_info("CU_REGR","Directed DONE", UVM_LOW)

        `uvm_info("CU_REGR","═══ RANDOM ═══", UVM_LOW)
        begin
            cu_tc201_full_random_seq s;
            s = cu_tc201_full_random_seq::type_id::create("tc201");
            s.num_tx = 500;
            s.start(m_sequencer);
        end
        begin
            cu_tc202_rtype_random_seq s;
            s = cu_tc202_rtype_random_seq::type_id::create("tc202");
            s.num_tx = 200;
            s.start(m_sequencer);
        end
        `uvm_info("CU_REGR","Random DONE", UVM_LOW)

        `uvm_info("CU_REGR","═══ CONSTRAINED RANDOM ═══", UVM_LOW)
        begin
            cu_tc301_weighted_seq s;
            s = cu_tc301_weighted_seq::type_id::create("tc301");
            s.num_tx = 1000;
            s.start(m_sequencer);
        end
        begin
            cu_tc302_mext_focus_seq s;
            s = cu_tc302_mext_focus_seq::type_id::create("tc302");
            s.num_tx = 100;
            s.start(m_sequencer);
        end
        begin
            cu_tc303_ls_pair_seq s;
            s = cu_tc303_ls_pair_seq::type_id::create("tc303");
            s.num_pairs = 100;
            s.start(m_sequencer);
        end
        begin
            cu_tc304_branch_cov_seq s;
            s = cu_tc304_branch_cov_seq::type_id::create("tc304");
            s.num_tx = 100;
            s.start(m_sequencer);
        end
        begin
            cu_tc305_jalr_fn3_nr0_seq s;
            s = cu_tc305_jalr_fn3_nr0_seq::type_id::create("tc305");
            s.num_tx = 50;
            s.start(m_sequencer);
        end
        `uvm_info("CU_REGR","Constrained Random DONE", UVM_LOW)

        `uvm_info("CU_REGR","═══ CORNER CASES ═══", UVM_LOW)
        `RUN_SEQ(cu_tc401_allzero_seq,       "tc401")
        `RUN_SEQ(cu_tc402_allones_seq,       "tc402")
        `RUN_SEQ(cu_tc403_opcode_sweep_seq,  "tc403")
        `RUN_SEQ(cu_tc404_remu_edge_seq,     "tc404")
        `RUN_SEQ(cu_tc405_jalr_boundary_seq, "tc405")
        `RUN_SEQ(cu_tc406_store_use_rs2_seq, "tc406")
        `uvm_info("CU_REGR","Corner Cases DONE", UVM_LOW)

        `uvm_info("CU_REGR","═══ ERROR / ILLEGAL ═══", UVM_LOW)
        begin
            cu_tc501_illegal_opc_seq s;
            s = cu_tc501_illegal_opc_seq::type_id::create("tc501");
            s.num_tx = 50;
            s.start(m_sequencer);
        end
        begin
            cu_tc502_undef_fn3_seq s;
            s = cu_tc502_undef_fn3_seq::type_id::create("tc502");
            s.num_tx = 20;
            s.start(m_sequencer);
        end
        `RUN_SEQ(cu_tc503_jalr_bad_fn3_seq,  "tc503")
        begin
            cu_tc504_itype_bad_fn7_seq s;
            s = cu_tc504_itype_bad_fn7_seq::type_id::create("tc504");
            s.num_tx = 20;
            s.start(m_sequencer);
        end
        `uvm_info("CU_REGR","Error/Illegal DONE", UVM_LOW)

	`uvm_info("CU_REGR","═══ ASSERT CLOSURE ═══", UVM_LOW)
	`RUN_SEQ(cu_tc998_assert_closure_seq, "tc998")
	`uvm_info("CU_REGR","Assert Closure DONE", UVM_LOW)

	`uvm_info("CU_REGR","═══ COVERAGE CLOSURE ═══", UVM_LOW)
	`RUN_SEQ(cu_tc999_cov_closure_seq, "tc999")
	`uvm_info("CU_REGR","Coverage Closure DONE", UVM_LOW)

	`uvm_info("CU_REGR","═══ ELSE CLOSURE ═══", UVM_LOW)
	`RUN_SEQ(cu_tc1000_else_closure_seq, "tc1000")
	`uvm_info("CU_REGR","Else Closure DONE", UVM_LOW)


	`uvm_info("CU_REGR","═══ FINAL ASSERT FIX ═══", UVM_LOW)
	`RUN_SEQ(cu_tc_final_assert_seq, "tc_final")
        `uvm_info("CU_REGR","═══ BRANCH CLOSURE ═══", UVM_LOW)
        begin
            cu_seq_item tx;

            // LOAD illegal fn_3 → hits LOAD default branch
            tx = cu_seq_item::type_id::create("load_bad_3");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LTYPE;
                cu_fn_3    == 3'b011;
            }) `uvm_fatal("CLOSURE","LOAD fn3=3 failed")
            finish_item(tx);

            tx = cu_seq_item::type_id::create("load_bad_6");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LTYPE;
                cu_fn_3    == 3'b110;
            }) `uvm_fatal("CLOSURE","LOAD fn3=6 failed")
            finish_item(tx);

            tx = cu_seq_item::type_id::create("load_bad_7");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_LTYPE;
                cu_fn_3    == 3'b111;
            }) `uvm_fatal("CLOSURE","LOAD fn3=7 failed")
            finish_item(tx);

            // STORE illegal fn_3 → hits STORE default branch
            tx = cu_seq_item::type_id::create("store_bad_3");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3    == 3'b011;
            }) `uvm_fatal("CLOSURE","STORE fn3=3 failed")
            finish_item(tx);

            tx = cu_seq_item::type_id::create("store_bad_4");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_STYPE;
                cu_fn_3    == 3'b100;
            }) `uvm_fatal("CLOSURE","STORE fn3=4 failed")
            finish_item(tx);

            // BRANCH illegal fn_3 → hits BRANCH default branch
            tx = cu_seq_item::type_id::create("branch_bad_2");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3    == 3'b010;
            }) `uvm_fatal("CLOSURE","BRANCH fn3=2 failed")
            finish_item(tx);

            tx = cu_seq_item::type_id::create("branch_bad_3");
            start_item(tx);
            if (!tx.randomize() with {
                cu_op_code == `OPCODE_BTYPE;
                cu_fn_3    == 3'b011;
            }) `uvm_fatal("CLOSURE","BRANCH fn3=3 failed")
            finish_item(tx);

        end
        `uvm_info("CU_REGR","Branch Closure DONE", UVM_LOW)
	

	`uvm_info("CU_REGR","═══ STRESS ═══", UVM_LOW)
        begin
            cu_tc601_b2b_toggle_seq s;
            s = cu_tc601_b2b_toggle_seq::type_id::create("tc601");
            s.num_cycles = 100;
            s.start(m_sequencer);
        end
        begin
            cu_tc602_rtype_sweep_seq s;
            s = cu_tc602_rtype_sweep_seq::type_id::create("tc602");
            s.num_cycles = 500;
            s.start(m_sequencer);
        end
        begin
            cu_tc603_max_random_seq s;
            s = cu_tc603_max_random_seq::type_id::create("tc603");
            s.num_tx = 1000;
            s.start(m_sequencer);
        end 
        `uvm_info("CU_REGR","Stress DONE", UVM_LOW)

        `uvm_info("CU_REGR",
            "═══════════════════════════════════\n  REGRESSION COMPLETE\n═══════════════════════════════════",
            UVM_LOW)
    endtask

    `undef RUN_SEQ

endclass

`endif // CU_SEQUENCE_SV`
