`ifndef INSTRUCTIONDECODER_SCOREBOARD_SV
`define INSTRUCTIONDECODER_SCOREBOARD_SV

`include "header.vh"

class InstructionDecoder_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(InstructionDecoder_scoreboard)

    uvm_analysis_imp #(InstructionDecoder_seq_item, InstructionDecoder_scoreboard) item_collected_export;

    int unsigned num_checked;
    int unsigned num_errors;

    function new(string name = "InstructionDecoder_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        item_collected_export = new("item_collected_export", this);
    endfunction

    // Reference model - direct transcription of InstructionDecoder RTL
    function void predict(bit [31:0] inst_out,
                           output bit [6:0]  op_code,
                           output bit [2:0]  fn_3,
                           output bit [6:0]  fn_7,
                           output bit [4:0]  rs_1,
                           output bit [4:0]  rs_2,
                           output bit [4:0]  rd,
                           output bit [31:0] imm,
                           output bit [4:0]  zimm,
                           output bit        csr_imm_sel,
                           output bit        illegal_inst,
                           output bit        ecall,
                           output bit        ebreak,
                           output bit        csr_enable,
                           output bit        mret);

        op_code      = `OPCODE_DEFAULT;
        fn_3         = `FUNCT3_0;
        fn_7         = `FUNCT7_NORMAL;
        rs_1         = '0;
        rs_2         = '0;
        rd           = '0;
        imm          = '0;
        zimm         = '0;
        csr_imm_sel  = 1'b0;
        illegal_inst = 1'b0;
        ecall        = 1'b0;
        ebreak       = 1'b0;
        csr_enable   = 1'b0;
        mret         = 1'b0;

        if (inst_out[6:0] == `OPCODE_RTYPE) begin
            op_code = inst_out[6:0];
            fn_3    = inst_out[14:12];
            fn_7    = inst_out[31:25];
            rs_1    = inst_out[19:15];
            rs_2    = inst_out[24:20];
            rd      = inst_out[11:7];
        end
        else if (inst_out[6:0] == `OPCODE_ITYPE) begin
            op_code = inst_out[6:0];
            fn_3    = inst_out[14:12];
            fn_7    = inst_out[31:25];
            rs_1    = inst_out[19:15];
            rd      = inst_out[11:7];
            imm     = {{20{inst_out[31]}}, inst_out[31:20]};
        end
        else if (inst_out[6:0] == `OPCODE_LTYPE) begin
            op_code = inst_out[6:0];
            fn_3    = inst_out[14:12];
            rs_1    = inst_out[19:15];
            rd      = inst_out[11:7];
            imm     = {{20{inst_out[31]}}, inst_out[31:20]};
        end
        else if (inst_out[6:0] == `OPCODE_JALR) begin
            fn_3 = inst_out[14:12];
            if (fn_3 == `FUNCT3_0) begin
                op_code = inst_out[6:0];
                rs_1    = inst_out[19:15];
                rd      = inst_out[11:7];
                imm     = {{20{inst_out[31]}}, inst_out[31:20]};
            end
            else
                illegal_inst = 1'b1;
        end
        else if (inst_out[6:0] == `OPCODE_STYPE) begin
            op_code = inst_out[6:0];
            fn_3    = inst_out[14:12];
            rs_1    = inst_out[19:15];
            rs_2    = inst_out[24:20];
            imm     = {{20{inst_out[31]}}, inst_out[31:25], inst_out[11:7]};
        end
        else if (inst_out[6:0] == `OPCODE_BTYPE) begin
            op_code = inst_out[6:0];
            fn_3    = inst_out[14:12];
            rs_1    = inst_out[19:15];
            rs_2    = inst_out[24:20];
            imm     = {{19{inst_out[31]}}, inst_out[31], inst_out[7],
                       inst_out[30:25], inst_out[11:8], 1'b0};
        end
        else if (inst_out[6:0] == `OPCODE_LUI) begin
            op_code = inst_out[6:0];
            rd      = inst_out[11:7];
            imm     = {inst_out[31:12], 12'b0};
        end
        else if (inst_out[6:0] == `OPCODE_AUIPC) begin
            op_code = inst_out[6:0];
            rd      = inst_out[11:7];
            imm     = {inst_out[31:12], 12'b0};
        end
        else if (inst_out[6:0] == `OPCODE_JAL) begin
            op_code = inst_out[6:0];
            rd      = inst_out[11:7];
            imm     = {{11{inst_out[31]}}, inst_out[31], inst_out[19:12],
                       inst_out[20], inst_out[30:21], 1'b0};
        end
        else if (inst_out[6:0] == `OPCODE_SYSTEM) begin
            fn_3 = inst_out[14:12];
            rd   = inst_out[11:7];

            if (fn_3 == `FUNCT3_0) begin
                op_code = inst_out[6:0];
                rs_1    = inst_out[19:15];
                imm     = {{20{1'b0}}, inst_out[31:20]};

                if (inst_out[31:20] == 12'h000)
                    ecall = 1'b1;
                else if (inst_out[31:20] == 12'h001)
                    ebreak = 1'b1;
                else if (inst_out[31:20] == 12'h302)
                    mret = 1'b1;
            end
            else if (fn_3 == `FUNCT3_1 || fn_3 == `FUNCT3_2 || fn_3 == `FUNCT3_3) begin
                op_code     = inst_out[6:0];
                rs_1        = inst_out[19:15];
                imm         = {{20{1'b0}}, inst_out[31:20]};
                csr_enable  = 1'b1;
                csr_imm_sel = 1'b0;
            end
            else if (fn_3 == `FUNCT3_5 || fn_3 == `FUNCT3_6 || fn_3 == `FUNCT3_7) begin
                op_code     = inst_out[6:0];
                zimm        = inst_out[19:15];
                imm         = {{20{1'b0}}, inst_out[31:20]};
                csr_enable  = 1'b1;
                csr_imm_sel = 1'b1;
            end
            else
                illegal_inst = 1'b1;
        end
        else begin
            illegal_inst = 1'b1;
        end

    endfunction

    function void write(InstructionDecoder_seq_item item);
        bit [6:0]  exp_op_code;
        bit [2:0]  exp_fn_3;
        bit [6:0]  exp_fn_7;
        bit [4:0]  exp_rs_1;
        bit [4:0]  exp_rs_2;
        bit [4:0]  exp_rd;
        bit [31:0] exp_imm;
        bit [4:0]  exp_zimm;
        bit        exp_csr_imm_sel;
        bit        exp_illegal_inst;
        bit        exp_ecall;
        bit        exp_ebreak;
        bit        exp_csr_enable;
        bit        exp_mret;

        num_checked++;

        predict(item.inst_out, exp_op_code, exp_fn_3, exp_fn_7, exp_rs_1, exp_rs_2,
                exp_rd, exp_imm, exp_zimm, exp_csr_imm_sel, exp_illegal_inst,
                exp_ecall, exp_ebreak, exp_csr_enable, exp_mret);

        if (exp_op_code      !== item.op_code      ||
            exp_fn_3         !== item.fn_3         ||
            exp_fn_7         !== item.fn_7         ||
            exp_rs_1         !== item.rs_1         ||
            exp_rs_2         !== item.rs_2         ||
            exp_rd           !== item.rd           ||
            exp_imm          !== item.imm          ||
            exp_zimm         !== item.zimm         ||
            exp_csr_imm_sel  !== item.csr_imm_sel  ||
            exp_illegal_inst !== item.illegal_inst ||
            exp_ecall        !== item.ecall        ||
            exp_ebreak       !== item.ebreak       ||
            exp_csr_enable   !== item.csr_enable   ||
            exp_mret         !== item.mret) begin

            num_errors++;
            `uvm_error("SB_MISMATCH",
                $sformatf("inst_out=0x%08h\n  EXP: op=%0h f3=%0h f7=%0h rs1=%0d rs2=%0d rd=%0d imm=0x%08h zimm=%0d csr_sel=%0b ill=%0b ecall=%0b ebrk=%0b csr_en=%0b mret=%0b\n  GOT: op=%0h f3=%0h f7=%0h rs1=%0d rs2=%0d rd=%0d imm=0x%08h zimm=%0d csr_sel=%0b ill=%0b ecall=%0b ebrk=%0b csr_en=%0b mret=%0b",
                item.inst_out,
                exp_op_code, exp_fn_3, exp_fn_7, exp_rs_1, exp_rs_2, exp_rd, exp_imm, exp_zimm, exp_csr_imm_sel, exp_illegal_inst, exp_ecall, exp_ebreak, exp_csr_enable, exp_mret,
                item.op_code, item.fn_3, item.fn_7, item.rs_1, item.rs_2, item.rd, item.imm, item.zimm, item.csr_imm_sel, item.illegal_inst, item.ecall, item.ebreak, item.csr_enable, item.mret))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB_REPORT", $sformatf("Checked=%0d Errors=%0d", num_checked, num_errors), UVM_LOW)
    endfunction

endclass

`endif
