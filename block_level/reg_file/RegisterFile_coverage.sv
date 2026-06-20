//-----------------------------------------------------------------------
// RegisterFile_coverage.sv
//-----------------------------------------------------------------------
class RegisterFile_coverage extends uvm_subscriber #(RegisterFile_seq_item);
    `uvm_component_utils(RegisterFile_coverage)

    RegisterFile_seq_item item;

    covergroup cg_RegisterFile;
        option.per_instance = 1;

        cp_rs1: coverpoint item.rs1 {
            bins zero     = {0};
            bins others[] = {[1:31]};
        }
        cp_rs2: coverpoint item.rs2 {
            bins zero     = {0};
            bins others[] = {[1:31]};
        }
        cp_rd: coverpoint item.rd {
            bins zero     = {0};
            bins others[] = {[1:31]};
        }
        cp_wr: coverpoint item.reg_wr;

        cp_same_rs1_rd: coverpoint (item.rs1 == item.rd) {
            bins hit  = {1};
            bins miss = {0};
        }
        cp_same_rs2_rd: coverpoint (item.rs2 == item.rd) {
            bins hit  = {1};
            bins miss = {0};
        }
        cp_rs1_eq_rs2: coverpoint (item.rs1 == item.rs2) {
            bins hit  = {1};
            bins miss = {0};
        }

        cx_wr_rd:                cross cp_wr, cp_rd;
        cx_write_then_readback:  cross cp_wr, cp_same_rs1_rd, cp_same_rs2_rd;

    endgroup

    function new(string name = "RegisterFile_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_RegisterFile = new();
    endfunction

    function void write(RegisterFile_seq_item t);
        item = t;
        cg_RegisterFile.sample();
    endfunction

endclass
