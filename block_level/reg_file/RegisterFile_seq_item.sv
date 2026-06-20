//-----------------------------------------------------------------------
// RegisterFile_seq_item.sv
// Transaction for the RegisterFile UVM testbench (WIDTH=32, ADDR_W=5)
//-----------------------------------------------------------------------
class RegisterFile_seq_item extends uvm_sequence_item;
    `uvm_object_utils(RegisterFile_seq_item)

    // stimulus, driven by the driver
    rand bit              reg_wr;
    rand bit [4:0]         rs1;
    rand bit [4:0]         rs2;
    rand bit [4:0]         rd;
    rand bit [31:0]        wd;

    // captured by the monitor, never randomized
    bit        rst_n;
    bit [31:0] rd1;
    bit [31:0] rd2;

    constraint c_valid_addr {
        rs1 inside {[0:31]};
        rs2 inside {[0:31]};
        rd  inside {[0:31]};
    }

    function new(string name = "RegisterFile_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "rst_n=%0b reg_wr=%0b rs1=%0d rs2=%0d rd=%0d wd=0x%0h rd1=0x%0h rd2=0x%0h",
            rst_n, reg_wr, rs1, rs2, rd, wd, rd1, rd2);
    endfunction

    function void do_copy(uvm_object rhs);
        RegisterFile_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            `uvm_fatal("DO_COPY", "Cast of rhs object failed")
        super.do_copy(rhs);
        rst_n  = rhs_.rst_n;
        reg_wr = rhs_.reg_wr;
        rs1    = rhs_.rs1;
        rs2    = rhs_.rs2;
        rd     = rhs_.rd;
        wd     = rhs_.wd;
        rd1    = rhs_.rd1;
        rd2    = rhs_.rd2;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        RegisterFile_seq_item rhs_;
        if (!$cast(rhs_, rhs)) return 0;
        return (reg_wr == rhs_.reg_wr) && (rs1 == rhs_.rs1) &&
               (rs2 == rhs_.rs2)       && (rd  == rhs_.rd)  &&
               (wd  == rhs_.wd);
    endfunction

endclass
