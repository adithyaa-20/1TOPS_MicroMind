`ifndef LSBCLEAR_SCOREBOARD_SV
`define LSBCLEAR_SCOREBOARD_SV

class LsbClear_scoreboard #(parameter WIDTH = 32) extends uvm_scoreboard;
    `uvm_component_param_utils(LsbClear_scoreboard #(WIDTH))

    uvm_analysis_imp #(LsbClear_seq_item #(WIDTH), LsbClear_scoreboard #(WIDTH)) analysis_export;

    int pass_count;
    int fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    function void write(LsbClear_seq_item #(WIDTH) trans);
        logic [WIDTH-1:0] exp_jalr_pc;
        logic             exp_misalign;

        // Reference model
        exp_jalr_pc  = {trans.alu_result[WIDTH-1:1], 1'b0};
        exp_misalign = (trans.alu_op == `ALU_JALR) && (exp_jalr_pc[1:0] != 2'b00);

        if (trans.jalr_pc !== exp_jalr_pc) begin
            `uvm_error("SB_FAIL",
                $sformatf("jalr_pc MISMATCH: alu_result=0x%0h got=0x%0h exp=0x%0h",
                          trans.alu_result, trans.jalr_pc, exp_jalr_pc))
            fail_count++;
        end else begin
            `uvm_info("SB_PASS",
                $sformatf("jalr_pc OK: alu_result=0x%0h jalr_pc=0x%0h",
                          trans.alu_result, trans.jalr_pc), UVM_HIGH)
            pass_count++;
        end

        if (trans.instruction_address_misalign !== exp_misalign) begin
            `uvm_error("SB_FAIL",
                $sformatf("misalign MISMATCH: alu_result=0x%0h alu_op=%0d got=%0b exp=%0b",
                          trans.alu_result, trans.alu_op, trans.instruction_address_misalign, exp_misalign))
            fail_count++;
        end else begin
            `uvm_info("SB_PASS",
                $sformatf("misalign OK: alu_result=0x%0h alu_op=%0d misalign=%0b",
                          trans.alu_result, trans.alu_op, trans.instruction_address_misalign), UVM_HIGH)
            pass_count++;
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB_REPORT",
            $sformatf("Scoreboard: PASS=%0d  FAIL=%0d", pass_count, fail_count), UVM_NONE)
    endfunction
endclass

`endif
