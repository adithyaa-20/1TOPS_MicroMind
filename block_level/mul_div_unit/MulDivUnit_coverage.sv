`ifndef MULDIVUNIT_COVERAGE_SV
`define MULDIVUNIT_COVERAGE_SV

class MulDivUnit_coverage extends uvm_subscriber #(MulDivUnit_seq_item);

    `uvm_component_utils(MulDivUnit_coverage)

    MulDivUnit_seq_item item;

    // Covergroup for normal MD operations
    covergroup cg_muldiv;

        cp_op: coverpoint item.alu_ctrl {
            bins mul   = {`ALU_MUL};
            bins mulh  = {`ALU_MULH};
            bins mulsu = {`ALU_MULSU};
            bins mulu  = {`ALU_MULU};
            bins div   = {`ALU_DIV};
            bins divu  = {`ALU_DIVU};
            bins rem   = {`ALU_REM};
            bins remu  = {`ALU_REMU};
            illegal_bins invalid = default;
        }

        cp_sign: coverpoint {item.rd_1[31], item.rd_2[31]} {
            bins pp = {2'b00};
            bins pn = {2'b01};
            bins np = {2'b10};
            bins nn = {2'b11};
        }

        cp_rd1_extreme: coverpoint item.rd_1 {
            bins zero     = {32'h0};
            bins one      = {32'h1};
            bins max_pos  = {32'h7FFF_FFFF};
            bins min_neg  = {32'h8000_0000};
            bins all_ones = {32'hFFFF_FFFF};
            bins other    = default;
        }

        cp_rd2_extreme: coverpoint item.rd_2 {
            bins zero     = {32'h0};
            bins one      = {32'h1};
            bins max_pos  = {32'h7FFF_FFFF};
            bins min_neg  = {32'h8000_0000};
            bins all_ones = {32'hFFFF_FFFF};
            bins other    = default;
        }

        // Busy-duration bins reflect current RTL timing: every
        // shortcut holds md_busy high for exactly 1 cycle; normal
        // ops now take 33 cycles (32 iterations + 1 shared settle
        // cycle through the same shortcut_pending release path).
        cp_busy_duration: coverpoint item.busy_cycle_count {
            bins shortcut_1cycle = {1};
            bins full_33         = {33};
            bins other           = default;
        }

        cx_op_sign: cross cp_op, cp_sign;

    endgroup

    // Separate covergroup for reset — sampled only on reset items
    covergroup cg_reset;
        cp_reset: coverpoint item.rst_n {
            bins rst_asserted = {1'b0};
            bins normal_op    = {1'b1};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_muldiv = new();
        cg_reset  = new();
    endfunction

    function automatic bit is_md_op(logic [5:0] ctrl);
        return (ctrl == `ALU_MUL  || ctrl == `ALU_DIV  ||
                ctrl == `ALU_REM  || ctrl == `ALU_REMU  ||
                ctrl == `ALU_MULH || ctrl == `ALU_DIVU  ||
                ctrl == `ALU_MULSU|| ctrl == `ALU_MULU);
    endfunction

    function void write(MulDivUnit_seq_item t);
        item = t;
        // Always sample reset covergroup
        cg_reset.sample();
        // Only sample MD covergroup for valid MD operations
        if (is_md_op(item.alu_ctrl))
            cg_muldiv.sample();
    endfunction

endclass

`endif
