`ifndef ALUUNIT_COVERAGE_SV
`define ALUUNIT_COVERAGE_SV

class AluUnit_coverage extends uvm_subscriber #(AluUnit_seq_item);
    `uvm_component_utils(AluUnit_coverage)

    AluUnit_seq_item item;

    // ─── Covergroup ──────────────────────────────────────────────────────────
    covergroup alu_cg;

        // Every opcode exercised
        cp_ctrl: coverpoint item.alu_ctrl {
            bins rtype[]  = {[1:10]};
            bins itype[]  = {[11:19]};
            bins ldst[]   = {[20:27]};
            bins branch[] = {[28:33]};
            bins jalr     = {34};
            bins mext[]   = {[35:42]};
        }

        // data_1 value categories
        cp_d1: coverpoint item.data_1 {
            bins zero      = {32'd0};
            bins all_ones  = {32'hFFFF_FFFF};
            bins pos_small = {[32'd1 : 32'd127]};
            bins neg_val   = {[32'h8000_0000 : 32'hFFFF_FFFE]};
            bins mid       = default;
        }

        // data_2 value categories
        cp_d2: coverpoint item.data_2 {
            bins zero      = {32'd0};
            bins all_ones  = {32'hFFFF_FFFF};
            bins pos_small = {[32'd1 : 32'd127]};
            bins neg_val   = {[32'h8000_0000 : 32'hFFFF_FFFE]};
            bins mid       = default;
        }

        // Branch outcome
        cp_branch: coverpoint item.branch_taken {
            bins taken     = {1'b1};
            bins not_taken = {1'b0};
        }

        // Opcode × branch outcome cross
        cx_ctrl_branch: cross cp_ctrl, cp_branch {
            ignore_bins rtype_taken  = binsof(cp_ctrl.rtype)  && binsof(cp_branch.taken);
            ignore_bins itype_taken  = binsof(cp_ctrl.itype)  && binsof(cp_branch.taken);
            ignore_bins ldst_taken   = binsof(cp_ctrl.ldst)   && binsof(cp_branch.taken);
            ignore_bins jalr_taken   = binsof(cp_ctrl.jalr)   && binsof(cp_branch.taken);
            ignore_bins mext_taken   = binsof(cp_ctrl.mext)   && binsof(cp_branch.taken);
        }

        // Result zero / non-zero
        cp_result_zero: coverpoint (item.alu_result == 32'd0) {
            bins is_zero  = {1'b1};
            bins non_zero = {1'b0};
        }
    
        cp_misalign_load: coverpoint item.misalign_load {
    bins aligned    = {1'b0};
    bins misaligned = {1'b1};
}

cp_misalign_store: coverpoint item.misalign_store {
    bins aligned    = {1'b0};
    bins misaligned = {1'b1};
}

// cross misalign with ldst opcodes only (ignore irrelevant opcode bins)
cx_ldst_misalign_load: cross cp_ctrl, cp_misalign_load {
    ignore_bins non_ldst = !binsof(cp_ctrl.ldst);
    // Store opcodes (SB=25,SH=26,SW=27 -> 0x19-0x1b) can never set misalign_load
    ignore_bins store_never_misalign_load =
        (binsof(cp_ctrl.ldst) intersect {[25:27]}) &&
        binsof(cp_misalign_load.misaligned);
}
cx_ldst_misalign_store: cross cp_ctrl, cp_misalign_store {
    ignore_bins non_ldst = !binsof(cp_ctrl.ldst);
    // Load opcodes (LB=20,LH=21,LW=22,LBU=23,LHU=24 -> 0x14-0x18) can never set misalign_store
    ignore_bins load_never_misalign_store =
        (binsof(cp_ctrl.ldst) intersect {[20:24]}) &&
        binsof(cp_misalign_store.misaligned);
}

    endgroup

    function new(string name = "AluUnit_coverage", uvm_component parent = null);
        super.new(name, parent);
        alu_cg = new();
    endfunction

    function void write(AluUnit_seq_item t);
        item = t;
        alu_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV",
            $sformatf("Functional Coverage = %.2f%%", alu_cg.get_coverage()),
            UVM_NONE)
    endfunction

endclass

`endif // ALUUNIT_COVERAGE_SV
