// ===================== ADDED SEQUENCES =====================

class extend_unit_dir_seq extends riscv_base_sequence #(extend_unit_seq_item);
    `uvm_object_utils(extend_unit_dir_seq)
    int unsigned n_sent;

    function new(string name = "extend_unit_dir_seq");
        super.new(name);
    endfunction

    // fixed imm_src (any 3-bit value, incl. 111) and fixed imm[31:7]
    task send(bit [2:0] src, bit [31:7] imm_val);
        extend_unit_seq_item tx;
        tx = extend_unit_seq_item::type_id::create("tx");
        start_item(tx);
        tx.c_valid_imm_src.constraint_mode(0);
        tx.c_sign_dist.constraint_mode(0);
        if (!tx.randomize() with { imm_src == src; imm == imm_val; })
            `uvm_fatal("EXT_ADD_SEQ", "Randomization failed")
        finish_item(tx);
        n_sent++;
    endtask

    task post_body();
        `uvm_info("SEQ_CNT", $sformatf("%s: %0d items", get_type_name(), n_sent), UVM_LOW)
    endtask
endclass

// 1. single 1 on each of the 25 imm bits, all 7 types (175 items)
class extend_unit_walk1_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_walk1_seq)
    function new(string name = "extend_unit_walk1_seq"); super.new(name); endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = 32'h1 << i;
                send(types[t], v[31:7]);
            end
    endtask
endclass

// 2. single 0 on each of the 25 imm bits, all 7 types (175 items)
class extend_unit_walk0_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_walk0_seq)
    function new(string name = "extend_unit_walk0_seq"); super.new(name); endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            for (int i = 7; i <= 31; i++) begin
                bit [31:0] v = ~(32'h1 << i);
                send(types[t], v[31:7]);
            end
    endtask
endclass

// 3. unused immediate bits vary, used bits fixed: output must not change (112 items)
class extend_unit_dontcare_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_dontcare_seq)
    function new(string name = "extend_unit_dontcare_seq"); super.new(name); endfunction
    function bit [31:0] used_mask(bit [2:0] t);
        case (t)
            `I_TYPE, `I_JALR: return 32'hFFF0_0000;
            `S_TYPE, `B_TYPE: return 32'hFE00_0F80;
            default:          return 32'hFFFF_F000;   // LUI, AUIPC, JAL
        endcase
    endfunction
    task body();
        bit [2:0] types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        foreach (types[t])
            repeat (2) begin
                bit [31:0] base = $urandom;
                repeat (8) begin
                    bit [31:0] v = (base & used_mask(types[t])) | ($urandom & ~used_mask(types[t]));
                    send(types[t], v[31:7]);
                end
            end
    endtask
endclass

// 4. 40 immediates x all 8 imm_src values (320 items)
class extend_unit_srcsweep_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_srcsweep_seq)
    function new(string name = "extend_unit_srcsweep_seq"); super.new(name); endfunction
    task body();
        bit [31:7] imms[40];
        bit [31:0] r;
        foreach (imms[i]) begin
            case (i)
                0: imms[i] = 25'h0000000;
                1: imms[i] = 25'h1FFFFFF;
                2: imms[i] = 25'h1000000;
                3: imms[i] = 25'h0FFFFFF;
                4: imms[i] = 25'h1555555;
                5: imms[i] = 25'h0AAAAAA;
                default: begin r = $urandom; imms[i] = r[31:7]; end
            endcase
        end
        foreach (imms[i])
            for (int s = 0; s < 8; s++) begin
                bit [2:0] sv = s;
                send(sv, imms[i]);
            end
    endtask
endclass

// 5. all 64 imm_src -> imm_src transitions, incl. 111 (128 items)
class extend_unit_srcpair_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_srcpair_seq)
    function new(string name = "extend_unit_srcpair_seq"); super.new(name); endfunction
    task body();
        for (int a = 0; a < 8; a++)
            for (int b = 0; b < 8; b++) begin
                bit [2:0]  sa = a;
                bit [2:0]  sb = b;
                bit [31:0] v1 = $urandom;
                bit [31:0] v2 = $urandom;
                send(sa, v1[31:7]);
                send(sb, v2[31:7]);
            end
    endtask
endclass

// 6. boundary immediates x all 7 types (56 items)
class extend_unit_boundary_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_boundary_seq)
    function new(string name = "extend_unit_boundary_seq"); super.new(name); endfunction
    task body();
        bit [2:0]  types[7] = '{`I_TYPE, `S_TYPE, `B_TYPE, `U_LUI, `U_AUIPC, `J_TYPE, `I_JALR};
        bit [31:7] imms[8]  = '{25'h0000000, 25'h1FFFFFF, 25'h1000000, 25'h0FFFFFF,
                                25'h0000001, 25'h0800000, 25'h1AAAAAA, 25'h0555555};
        foreach (types[t])
            foreach (imms[i]) send(types[t], imms[i]);
    endtask
endclass

// 7. imm_src = 111: output must be 0 (27 items)
class extend_unit_undefzero_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_undefzero_seq)
    function new(string name = "extend_unit_undefzero_seq"); super.new(name); endfunction
    task body();
        for (int i = 7; i <= 31; i++) begin
            bit [31:0] v = 32'h1 << i;
            send(`IMM_UNDEF, v[31:7]);
        end
        send(`IMM_UNDEF, 25'h0000000);
        send(`IMM_UNDEF, 25'h1FFFFFF);
    endtask
endclass

// 8. 1000 random items with imm_src uniform over all 8 values
class extend_unit_randundef_seq extends extend_unit_dir_seq;
    `uvm_object_utils(extend_unit_randundef_seq)
    function new(string name = "extend_unit_randundef_seq"); super.new(name); endfunction
    task body();
        extend_unit_seq_item tx;
        repeat (1000) begin
            tx = extend_unit_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_valid_imm_src.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("EXT_ADD_SEQ", "Randomization failed")
            finish_item(tx);
            n_sent++;
        end
    endtask
endclass
