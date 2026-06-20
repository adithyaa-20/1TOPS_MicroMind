`ifndef INSTRUCTIONDECODER_SCOREBOARD_SV
`define INSTRUCTIONDECODER_SCOREBOARD_SV

`include "header.vh"

class InstructionDecoder_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(InstructionDecoder_scoreboard)

    uvm_analysis_imp #(InstructionDecoder_seq_item, InstructionDecoder_scoreboard) analysis_export;

    int pass_count;
    int fail_count;

    function new(string name = "InstructionDecoder_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
        pass_count = 0;
        fail_count = 0;
    endfunction

    //-------------------------------------------------------------------------
    // Reference model: mirrors the RTL always@(*) logic
    //-------------------------------------------------------------------------
    function automatic void predict(
        input  logic [31:0] inst,
        output logic [6:0]  exp_op_code,
        output logic [2:0]  exp_fn_3,
        output logic [6:0]  exp_fn_7,
        output logic [4:0]  exp_rs_1,
        output logic [4:0]  exp_rs_2,
        output logic [4:0]  exp_rd,
        output logic [31:0] exp_imm,
        output logic [31:0] exp_zimm,
        output logic        exp_csr_imm_sel,
        output logic        exp_illegal_inst,
        output logic        exp_ecall,
        output logic        exp_ebreak,
        output logic        exp_csr_enable,
        output logic        exp_mret
    );
        // Defaults (same as RTL)
        exp_op_code      = `OPCODE_DEFAULT;
        exp_fn_3         = `FUNCT3_0;
        exp_fn_7         = `FUNCT7_NORMAL;
        exp_rs_1         = 5'b0;
        exp_rs_2         = 5'b0;
        exp_rd           = 5'b0;
        exp_imm          = 32'b0;
        exp_zimm         = 32'b0;
        exp_csr_imm_sel  = 1'b0;
        exp_illegal_inst = 1'b0;
        exp_ecall        = 1'b0;
        exp_ebreak       = 1'b0;
        exp_mret         = 1'b0;
        exp_csr_enable   = 1'b0;

        case (inst[6:0])
            `OPCODE_RTYPE: begin
                exp_op_code = `OPCODE_RTYPE;
                exp_fn_3    = inst[14:12];
                exp_fn_7    = inst[31:25];
                exp_rs_1    = inst[19:15];
                exp_rs_2    = inst[24:20];
                exp_rd      = inst[11:7];
            end
            `OPCODE_ITYPE: begin
                exp_op_code = `OPCODE_ITYPE;
                exp_fn_3    = inst[14:12];
                exp_fn_7    = inst[31:25];
                exp_rs_1    = inst[19:15];
                exp_rd      = inst[11:7];
                exp_imm     = {{20{inst[31]}}, inst[31:20]};
            end
            `OPCODE_LTYPE: begin
                exp_op_code = `OPCODE_LTYPE;
                exp_fn_3    = inst[14:12];
                exp_rs_1    = inst[19:15];
                exp_rd      = inst[11:7];
                exp_imm     = {{20{inst[31]}}, inst[31:20]};
            end
            `OPCODE_STYPE: begin
                exp_op_code = `OPCODE_STYPE;
                exp_fn_3    = inst[14:12];
                exp_rs_1    = inst[19:15];
                exp_rs_2    = inst[24:20];
                exp_imm     = {{20{inst[31]}}, inst[31:25], inst[11:7]};
            end
            `OPCODE_BTYPE: begin
                exp_op_code = `OPCODE_BTYPE;
                exp_fn_3    = inst[14:12];
                exp_rs_1    = inst[19:15];
                exp_rs_2    = inst[24:20];
                exp_imm     = {{19{inst[31]}}, inst[31],
                               inst[7], inst[30:25],
                               inst[11:8], 1'b0};
            end
            `OPCODE_LUI: begin
                exp_op_code = `OPCODE_LUI;
                exp_rd      = inst[11:7];
                exp_imm     = {inst[31:12], 12'b0};
            end
            `OPCODE_AUIPC: begin
                exp_op_code = `OPCODE_AUIPC;
                exp_rd      = inst[11:7];
                exp_imm     = {inst[31:12], 12'b0};
            end
            `OPCODE_JAL: begin
                exp_op_code = `OPCODE_JAL;
                exp_rd      = inst[11:7];
                exp_imm     = {{11{inst[31]}}, inst[31],
                               inst[19:12], inst[20],
                               inst[30:21], 1'b0};
            end
            `OPCODE_JALR: begin
                if (inst[14:12] == `FUNCT3_0) begin
                    exp_op_code = `OPCODE_JALR;
                    exp_fn_3    = inst[14:12];
                    exp_rs_1    = inst[19:15];
                    exp_rd      = inst[11:7];
                    exp_imm     = {{20{inst[31]}}, inst[31:20]};
                end else begin
                    exp_illegal_inst = 1'b1;
                end
            end
            `OPCODE_SYSTEM: begin
                exp_op_code = `OPCODE_SYSTEM;
                exp_fn_3    = inst[14:12];
                exp_rs_1    = inst[19:15];
                exp_rd      = inst[11:7];
                exp_imm     = {20'b0, inst[31:20]};
                if (inst[14:12] == `FUNCT3_0) begin
                    case (inst[31:20])
                        12'b000000000000: exp_ecall  = 1'b1;
                        12'b000000000001: exp_ebreak = 1'b1;
                        12'b001100000010: exp_mret   = 1'b1;
                        default:          exp_illegal_inst = 1'b1;
                    endcase
                end else begin
                    exp_csr_enable  = 1'b1;
                    exp_zimm        = {27'b0, inst[19:15]};
                    exp_csr_imm_sel = inst[14];
                end
            end
            default: begin
                exp_illegal_inst = 1'b1;
            end
        endcase
    endfunction

    //-------------------------------------------------------------------------
    // write() — called by monitor via analysis port
    //-------------------------------------------------------------------------
    function void write(InstructionDecoder_seq_item txn);
        logic [6:0]  exp_op_code;
        logic [2:0]  exp_fn_3;
        logic [6:0]  exp_fn_7;
        logic [4:0]  exp_rs_1, exp_rs_2, exp_rd;
        logic [31:0] exp_imm, exp_zimm;
        logic        exp_csr_imm_sel, exp_illegal_inst;
        logic        exp_ecall, exp_ebreak, exp_csr_enable, exp_mret;
        bit          ok;

        predict(txn.inst_out,
                exp_op_code, exp_fn_3, exp_fn_7,
                exp_rs_1, exp_rs_2, exp_rd,
                exp_imm, exp_zimm,
                exp_csr_imm_sel, exp_illegal_inst,
                exp_ecall, exp_ebreak, exp_csr_enable, exp_mret);

        ok = 1;
        if (txn.op_code      !== exp_op_code)      begin `uvm_error("SB", $sformatf("inst=0x%08h op_code      EXP=%07b GOT=%07b", txn.inst_out, exp_op_code,      txn.op_code))      ok=0; end
        if (txn.fn_3         !== exp_fn_3)         begin `uvm_error("SB", $sformatf("inst=0x%08h fn_3         EXP=%03b GOT=%03b", txn.inst_out, exp_fn_3,          txn.fn_3))         ok=0; end
        if (txn.fn_7         !== exp_fn_7)         begin `uvm_error("SB", $sformatf("inst=0x%08h fn_7         EXP=%07b GOT=%07b", txn.inst_out, exp_fn_7,          txn.fn_7))         ok=0; end
        if (txn.rs_1         !== exp_rs_1)         begin `uvm_error("SB", $sformatf("inst=0x%08h rs_1         EXP=%0d  GOT=%0d",  txn.inst_out, exp_rs_1,          txn.rs_1))         ok=0; end
        if (txn.rs_2         !== exp_rs_2)         begin `uvm_error("SB", $sformatf("inst=0x%08h rs_2         EXP=%0d  GOT=%0d",  txn.inst_out, exp_rs_2,          txn.rs_2))         ok=0; end
        if (txn.rd           !== exp_rd)           begin `uvm_error("SB", $sformatf("inst=0x%08h rd           EXP=%0d  GOT=%0d",  txn.inst_out, exp_rd,            txn.rd))           ok=0; end
        if (txn.imm          !== exp_imm)          begin `uvm_error("SB", $sformatf("inst=0x%08h imm          EXP=0x%08h GOT=0x%08h", txn.inst_out, exp_imm,       txn.imm))          ok=0; end
        if (txn.zimm         !== exp_zimm)         begin `uvm_error("SB", $sformatf("inst=0x%08h zimm         EXP=0x%08h GOT=0x%08h", txn.inst_out, exp_zimm,      txn.zimm))         ok=0; end
        if (txn.csr_imm_sel  !== exp_csr_imm_sel)  begin `uvm_error("SB", $sformatf("inst=0x%08h csr_imm_sel EXP=%0b GOT=%0b",  txn.inst_out, exp_csr_imm_sel,    txn.csr_imm_sel))  ok=0; end
        if (txn.illegal_inst !== exp_illegal_inst) begin `uvm_error("SB", $sformatf("inst=0x%08h illegal_inst EXP=%0b GOT=%0b",  txn.inst_out, exp_illegal_inst,   txn.illegal_inst)) ok=0; end
        if (txn.ecall        !== exp_ecall)        begin `uvm_error("SB", $sformatf("inst=0x%08h ecall        EXP=%0b GOT=%0b",  txn.inst_out, exp_ecall,          txn.ecall))        ok=0; end
        if (txn.ebreak       !== exp_ebreak)       begin `uvm_error("SB", $sformatf("inst=0x%08h ebreak       EXP=%0b GOT=%0b",  txn.inst_out, exp_ebreak,         txn.ebreak))       ok=0; end
        if (txn.csr_enable   !== exp_csr_enable)   begin `uvm_error("SB", $sformatf("inst=0x%08h csr_enable   EXP=%0b GOT=%0b",  txn.inst_out, exp_csr_enable,     txn.csr_enable))   ok=0; end
        if (txn.mret         !== exp_mret)         begin `uvm_error("SB", $sformatf("inst=0x%08h mret         EXP=%0b GOT=%0b",  txn.inst_out, exp_mret,           txn.mret))         ok=0; end

        if (ok) begin
            pass_count++;
            `uvm_info("SB", $sformatf("PASS [%0d] inst=0x%08h", pass_count, txn.inst_out), UVM_HIGH)
        end else begin
            fail_count++;
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("=== Scoreboard Summary: PASS=%0d  FAIL=%0d ===",
                  pass_count, fail_count), UVM_NONE)
        if (fail_count > 0)
            `uvm_error("SB", "TEST FAILED — mismatches detected")
    endfunction

endclass : InstructionDecoder_scoreboard

`endif // INSTRUCTIONDECODER_SCOREBOARD_SV
