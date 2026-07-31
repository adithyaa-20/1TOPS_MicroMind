`ifndef LSBCLEAR_COVERAGE_SV
`define LSBCLEAR_COVERAGE_SV

class LsbClear_coverage #(parameter WIDTH = 32) extends uvm_component;
    `uvm_component_param_utils(LsbClear_coverage #(WIDTH))

    uvm_analysis_imp #(LsbClear_seq_item #(WIDTH), LsbClear_coverage #(WIDTH)) analysis_export;

    LsbClear_seq_item #(WIDTH) trans;

    covergroup lsb_clear_cg;
        // All 4 LSB[1:0] patterns
        cp_lsb2: coverpoint trans.alu_result[1:0] {
            bins aligned      = {2'b00};
            bins lsb_set      = {2'b01};
            bins bit1_set     = {2'b10};
            bins both_set     = {2'b11};
        }

        // Misalignment flag
        cp_misalign: coverpoint trans.instruction_address_misalign {
            bins no_misalign  = {1'b0};
            bins misalign     = {1'b1};
        }

        // Is the op a JALR?
        cp_op: coverpoint (trans.alu_op == `ALU_JALR) {
            bins is_jalr  = {1'b1};
            bins not_jalr = {1'b0};
        }

        // jalr_pc LSB must always be 0
        cp_jalr_lsb: coverpoint trans.jalr_pc[0] {
            bins lsb_zero     = {1'b0};
        }

        // Corner cases
        cp_corners: coverpoint trans.alu_result {
            bins all_zeros    = {'0};
            bins all_ones     = {'1};
            bins others       = default;
        }

        // Cross: op qualifier vs LSB pattern vs misalign flag
        cx_op_lsb_misalign: cross cp_op, cp_lsb2, cp_misalign {
            // non-JALR ops must never assert misalign
            illegal_bins misalign_when_not_jalr =
                binsof(cp_op.not_jalr) && binsof(cp_misalign.misalign);

            // JALR + aligned(00) or lsb_set(01) both collapse to jalr_pc[1:0]==00
            // after bit-0 clear -> misalign must NEVER assert
            illegal_bins misalign_when_post_clear_aligned =
                binsof(cp_op.is_jalr)
                && (binsof(cp_lsb2.aligned) || binsof(cp_lsb2.lsb_set))
                && binsof(cp_misalign.misalign);

            // JALR + bit1_set(10) or both_set(11) -> jalr_pc[1:0]==10 after clear
            // -> misalign must ALWAYS assert
            illegal_bins no_misalign_when_jalr_bit1_set =
                binsof(cp_op.is_jalr)
                && (binsof(cp_lsb2.bit1_set) || binsof(cp_lsb2.both_set))
                && binsof(cp_misalign.no_misalign);
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        lsb_clear_cg = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    function void write(LsbClear_seq_item #(WIDTH) t);
        trans = t;
        lsb_clear_cg.sample();
    endfunction
endclass

`endif
