//-----------------------------------------------------------------------
// RegisterFile_scoreboard.sv
//
// Reference model: a shadow 32 x WIDTH register array.
// For each observed item, the expected rd1/rd2 are computed from the
// shadow array BEFORE applying this item's own write -- this mirrors
// the DUT, where a write issued this cycle is only visible to reads
// on the following cycle (combinational read, synchronous write).
//-----------------------------------------------------------------------
class RegisterFile_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(RegisterFile_scoreboard)

    uvm_analysis_imp #(RegisterFile_seq_item, RegisterFile_scoreboard) ap_imp;

    bit [31:0] shadow_regs[32];
    int        match_cnt;
    int        mismatch_cnt;

    function new(string name = "RegisterFile_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        ap_imp = new("ap_imp", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        reset_model();
    endfunction

    function void reset_model();
        foreach (shadow_regs[i]) shadow_regs[i] = '0;
    endfunction

    function void write(RegisterFile_seq_item item);
        bit [31:0] exp_rd1, exp_rd2;

        if (!item.rst_n) begin
            reset_model();
            return;
        end

        exp_rd1 = (item.rs1 == 0) ? 32'h0 : shadow_regs[item.rs1];
        exp_rd2 = (item.rs2 == 0) ? 32'h0 : shadow_regs[item.rs2];

        if (exp_rd1 !== item.rd1 || exp_rd2 !== item.rd2) begin
            mismatch_cnt++;
            `uvm_error("SCOREBOARD",
                $sformatf("MISMATCH: %s | expected rd1=0x%0h rd2=0x%0h",
                          item.convert2string(), exp_rd1, exp_rd2))
        end else begin
            match_cnt++;
            `uvm_info("SCOREBOARD",
                $sformatf("MATCH: %s", item.convert2string()), UVM_HIGH)
        end

        if (item.reg_wr && item.rd != 0)
            shadow_regs[item.rd] = item.wd;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD",
            $sformatf("Total matches=%0d mismatches=%0d", match_cnt, mismatch_cnt),
            UVM_LOW)
        if (mismatch_cnt != 0)
            `uvm_error("SCOREBOARD", "Scoreboard reported mismatches - check log")
    endfunction

endclass
