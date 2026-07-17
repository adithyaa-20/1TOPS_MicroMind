`ifndef ALUUNIT_SCOREBOARD_SV
`define ALUUNIT_SCOREBOARD_SV

class AluUnit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(AluUnit_scoreboard)

    uvm_analysis_imp #(AluUnit_seq_item, AluUnit_scoreboard) analysis_export;

    // ─── Statistics ──────────────────────────────────────────────────────────
    int unsigned pass_count = 0;
    int unsigned fail_count = 0;

    // ─── Opcode localparams (must match header.vh & seq_item) ────────────────
    localparam ALU_DEFAULT = 0;
    // R-TYPE
    localparam ALU_ADD=1,  ALU_SUB=2,  ALU_XOR=3,  ALU_OR=4,   ALU_AND=5;
    localparam ALU_SLL=6,  ALU_SRL=7,  ALU_SRA=8,  ALU_SLT=9,  ALU_SLTU=10;
    // I-TYPE
    localparam ALU_ADDI=11, ALU_XORI=12, ALU_ORI=13, ALU_ANDI=14;
    localparam ALU_SLLI=15, ALU_SRLI=16, ALU_SRAI=17;
    localparam ALU_SLTI=18, ALU_SLTIU=19;
    // LOAD
    localparam ALU_LB=20, ALU_LH=21, ALU_LW=22, ALU_LBU=23, ALU_LHU=24;
    // STORE
    localparam ALU_SB=25, ALU_SH=26, ALU_SW=27;
    // BRANCH
    localparam ALU_BEQ=28, ALU_BNE=29, ALU_BLT=30, ALU_BGE=31;
    localparam ALU_BLTU=32, ALU_BGEU=33;
    // JUMP
    localparam ALU_JALR=34;
    // M-EXT
    localparam ALU_MUL=35, ALU_DIV=36, ALU_REM=37, ALU_REMU=38;
    localparam ALU_MULH=39, ALU_DIVU=40, ALU_MULSU=41, ALU_MULU=42;

    function new(string name = "AluUnit_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    // ─── Reference model ─────────────────────────────────────────────────────
    function automatic void ref_model(
        input  logic [31:0] d1, d2,
        input  logic [5:0]  ctrl,
        output logic [31:0] exp_result,
        output logic        exp_branch,
        output logic        exp_misalign_load,
        output logic        exp_misalign_store
    );
        exp_result         = 32'd0;
        exp_branch         = 1'b0;
        exp_misalign_load  = 1'b0;
        exp_misalign_store = 1'b0;
        case (ctrl)
            // R-TYPE / I-TYPE arithmetic (same operation)
            ALU_ADD, ALU_ADDI: exp_result = d1 + d2;
            ALU_SUB:           exp_result = d1 - d2;
            ALU_XOR, ALU_XORI: exp_result = d1 ^ d2;
            ALU_OR,  ALU_ORI:  exp_result = d1 | d2;
            ALU_AND, ALU_ANDI: exp_result = d1 & d2;
            ALU_SLL, ALU_SLLI: exp_result = d1 << d2[4:0];
            ALU_SRL, ALU_SRLI: exp_result = d1 >> d2[4:0];
            ALU_SRA, ALU_SRAI: exp_result = $signed(d1) >>> d2[4:0];
            ALU_SLT, ALU_SLTI: exp_result = ($signed(d1) < $signed(d2)) ?
                                             32'd1 : 32'd0;
            ALU_SLTU, ALU_SLTIU: exp_result = (d1 < d2) ? 32'd1 : 32'd0;
            // LOAD
            ALU_LB, ALU_LH, ALU_LW, ALU_LBU, ALU_LHU: begin
                exp_result = d1 + d2;
                exp_misalign_load = (exp_result[1:0] != 2'b00);
            end
            // STORE
            ALU_SB, ALU_SH, ALU_SW: begin
                exp_result = d1 + d2;
                exp_misalign_store = (exp_result[1:0] != 2'b00);
            end
            // BRANCH
            ALU_BEQ:  exp_branch = (d1 == d2);
            ALU_BNE:  exp_branch = (d1 != d2);
            ALU_BLT:  exp_branch = ($signed(d1) < $signed(d2));
            ALU_BGE:  exp_branch = ($signed(d1) >= $signed(d2));
            ALU_BLTU: exp_branch = (d1 < d2);
            ALU_BGEU: exp_branch = (d1 >= d2);
            // JALR – clear LSB
            ALU_JALR: exp_result = (d1 + d2) & 32'hFFFF_FFFE;
            // M-EXT stub (not implemented in RTL → expect 0)
            ALU_MUL, ALU_DIV, ALU_REM, ALU_REMU,
            ALU_MULH, ALU_DIVU, ALU_MULSU, ALU_MULU:
                exp_result = 32'd0;
            default: begin
                exp_result         = 32'd0;
                exp_branch         = 1'b0;
                exp_misalign_load  = 1'b0;
                exp_misalign_store = 1'b0;
            end
        endcase
    endfunction

    // ─── Check ───────────────────────────────────────────────────────────────
    function void write(AluUnit_seq_item item);
        logic [31:0] exp_result;
        logic        exp_branch;
        logic        exp_misalign_load;
        logic        exp_misalign_store;

        ref_model(item.data_1, item.data_2, item.alu_ctrl,
                  exp_result, exp_branch, exp_misalign_load, exp_misalign_store);

        if ((item.alu_result     === exp_result)         &&
            (item.branch_taken   === exp_branch)         &&
            (item.misalign_load  === exp_misalign_load)  &&
            (item.misalign_store === exp_misalign_store)) begin
            pass_count++;
            `uvm_info("SCB", $sformatf("PASS – %s", item.convert2string()), UVM_MEDIUM)
        end else begin
            fail_count++;
            `uvm_error("SCB", $sformatf(
                "FAIL – %s | exp_result=0x%08h exp_branch=%0b exp_misalign_load=%0b exp_misalign_store=%0b",
                item.convert2string(), exp_result, exp_branch,
                exp_misalign_load, exp_misalign_store))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCB", $sformatf(
            "=== Scoreboard Summary: PASS=%0d  FAIL=%0d ===",
            pass_count, fail_count), UVM_NONE)
        if (fail_count > 0)
            `uvm_error("SCB", "One or more transactions FAILED.")
        else
            `uvm_info("SCB", "All transactions PASSED.", UVM_NONE)
    endfunction

endclass

`endif // ALUUNIT_SCOREBOARD_SV
