`ifndef PC_COVERAGE_SV
`define PC_COVERAGE_SV

class Pc_coverage extends uvm_subscriber #(Pc_seq_item);

    `uvm_component_utils(Pc_coverage)

    Pc_seq_item item;

    covergroup cg_pc_src;
        option.per_instance = 1;
        cp_pc_src : coverpoint item.pc_src {
            bins next_in = {`PC_NEXT_IN};
            bins target   = {`PC_TARGET};
            bins jalr     = {`JALR_PC};
            bins mret     = {`MRET_PC};
            bins trap     = {`TRAP_PC};
            bins illegal  = default;
        }
    endgroup

    covergroup cg_freeze_buffer;
        option.per_instance = 1;
        cp_freeze : coverpoint item.pc_freeze;
        cp_buffer_full : coverpoint item.buffer_full;
        cross cp_freeze, cp_buffer_full;
    endgroup

    covergroup cg_reset;
        option.per_instance = 1;
        cp_rst_n : coverpoint item.rst_n;
    endgroup

    covergroup cg_src_cross_freeze;
        option.per_instance = 1;
        option.cross_auto_bin_max = 0;
        cp_src : coverpoint item.pc_src {
            bins next_in = {`PC_NEXT_IN};
            bins target   = {`PC_TARGET};
            bins jalr     = {`JALR_PC};
            bins mret     = {`MRET_PC};
            bins trap     = {`TRAP_PC};
        }
        cp_frz : coverpoint item.pc_freeze;
        cross cp_src, cp_frz;
    endgroup

    function new(string name = "Pc_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_pc_src           = new();
        cg_freeze_buffer     = new();
        cg_reset             = new();
        cg_src_cross_freeze  = new();
    endfunction

    function void write(Pc_seq_item t);
        item = t;
        cg_pc_src.sample();
        cg_freeze_buffer.sample();
        cg_reset.sample();
        cg_src_cross_freeze.sample();
    endfunction

endclass

`endif
