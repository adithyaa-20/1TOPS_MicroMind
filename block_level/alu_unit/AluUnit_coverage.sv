`ifndef ALUUNIT_COVERAGE_SV
`define ALUUNIT_COVERAGE_SV

class AluUnit_coverage extends uvm_subscriber #(AluUnit_seq_item);
    `uvm_component_utils(AluUnit_coverage)

    AluUnit_seq_item item;

    // Helper flags computed in write() before sampling
    bit is_add_op;      // ADD, ADDI, loads, stores, JALR (adder path, cin = 0)
    bit is_sub_op;      // SUB (adder path, cin = 1)
    bit add_cout;       // carry out of data_1 + data_2
    bit sub_borrow;     // data_1 < data_2 (unsigned)
    bit is_shift_op;    // SLL SRL SRA SLLI SRLI SRAI

    covergroup alu_cg;
        cp_ctrl: coverpoint item.alu_ctrl {
            bins dflt     = {0};
            bins undef_op = {[43:63]};
            bins rtype[]  = {[1:10]};
            bins itype[]  = {[11:19]};
            bins ldst[]   = {[20:27]};
            bins branch[] = {[28:33]};
            bins jalr     = {34};
            bins mext[]   = {[35:42]};
        }

        cp_d1: coverpoint item.data_1 {
            bins zero      = {32'd0};
            bins all_ones  = {32'hFFFF_FFFF};
            bins pos_small = {[32'd1 : 32'd127]};
            bins neg_val   = {[32'h8000_0000 : 32'hFFFF_FFFE]};
            bins mid       = default;
        }

        cp_d2: coverpoint item.data_2 {
            bins zero      = {32'd0};
            bins all_ones  = {32'hFFFF_FFFF};
            bins pos_small = {[32'd1 : 32'd127]};
            bins neg_val   = {[32'h8000_0000 : 32'hFFFF_FFFE]};
            bins mid       = default;
        }

        cp_branch: coverpoint item.branch_taken {
            bins taken     = {1'b1};
            bins not_taken = {1'b0};
        }

        cx_ctrl_branch: cross cp_ctrl, cp_branch {
            ignore_bins dflt_taken   = binsof(cp_ctrl.dflt)   && binsof(cp_branch.taken);
            ignore_bins undef_taken  = binsof(cp_ctrl.undef_op)  && binsof(cp_branch.taken);
            ignore_bins rtype_taken  = binsof(cp_ctrl.rtype)  && binsof(cp_branch.taken);
            ignore_bins itype_taken  = binsof(cp_ctrl.itype)  && binsof(cp_branch.taken);
            ignore_bins ldst_taken   = binsof(cp_ctrl.ldst)   && binsof(cp_branch.taken);
            ignore_bins jalr_taken   = binsof(cp_ctrl.jalr)   && binsof(cp_branch.taken);
            ignore_bins mext_taken   = binsof(cp_ctrl.mext)   && binsof(cp_branch.taken);
        }

        cp_result_zero: coverpoint (item.alu_result == 32'd0) {
            bins is_zero  = {1'b1};
            bins non_zero = {1'b0};
        }

        // ---- Adder path (Kogge-Stone) ----
        cp_add_cout: coverpoint add_cout iff (is_add_op) {
            bins no_carry = {1'b0};
            bins carry    = {1'b1};
        }

        cp_shamt: coverpoint item.data_2[4:0] iff (is_shift_op) {
            bins sh[] = {[0:31]};
        }

        cp_sub_borrow: coverpoint sub_borrow iff (is_sub_op) {
            bins no_borrow = {1'b0};
            bins borrow    = {1'b1};
        }
    endgroup

    function new(string name = "AluUnit_coverage", uvm_component parent = null);
        super.new(name, parent);
        alu_cg = new();
    endfunction

    function void write(AluUnit_seq_item t);
        bit [32:0] wide_sum;
        item       = t;
        is_add_op  = (t.alu_ctrl == 6'd1)  || (t.alu_ctrl == 6'd11) ||
                     (t.alu_ctrl >= 6'd20 && t.alu_ctrl <= 6'd27)   ||
                     (t.alu_ctrl == 6'd34);
        is_sub_op  = (t.alu_ctrl == 6'd2);
        is_shift_op = (t.alu_ctrl == 6'd6)  || (t.alu_ctrl == 6'd7)  ||
                      (t.alu_ctrl == 6'd8)  || (t.alu_ctrl == 6'd15) ||
                      (t.alu_ctrl == 6'd16) || (t.alu_ctrl == 6'd17);
        wide_sum   = {1'b0, t.data_1} + {1'b0, t.data_2};
        add_cout   = wide_sum[32];
        sub_borrow = (t.data_1 < t.data_2);
        alu_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV",
            $sformatf("Functional Coverage = %.2f%%", alu_cg.get_coverage()),
            UVM_NONE)
    endfunction

endclass

`endif // ALUUNIT_COVERAGE_SV
