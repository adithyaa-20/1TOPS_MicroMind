`timescale 1ns/1ps

module inst_decoder_tb;

    // Inputs
    reg [31:0] inst_out;
    reg stall_id;

    // Outputs
    wire [6:0] op_code;
    wire [2:0] fn_3;
    wire [6:0] fn_7;
    wire [4:0] rs_1;
    wire [4:0] rs_2;
    wire [4:0] rd;
    wire [31:0] imm;
    wire illegal_inst;
    wire ecall;
    wire ebreak;
    wire csr_enable;
    wire mret;

    // DUT instantiation
    inst_decoder uut (
        .inst_out(inst_out),
        .stall_id(stall_id),
        .op_code(op_code),
        .fn_3(fn_3),
        .fn_7(fn_7),
        .rs_1(rs_1),
        .rs_2(rs_2),
        .rd(rd),
        .imm(imm),
        .illegal_inst(illegal_inst),
        .ecall(ecall),
        .ebreak(ebreak),
        .csr_enable(csr_enable),
        .mret(mret)
    );

    // Test sequence
    initial begin

        $display("Starting Decoder Test...");
        $monitor("time=%0t inst=%h opcode=%b rd=%d rs1=%d rs2=%d imm=%h ecall=%b ebreak=%b mret=%b illegal=%b",
                  $time, inst_out, op_code, rd, rs_1, rs_2, imm, ecall, ebreak, mret, illegal_inst);

        stall_id = 0;

        // 🔹 R-type (ADD x1, x2, x3)
        inst_out = 32'b0000000_00011_00010_000_00001_0110011;
        #10;

        // 🔹 I-type (ADDI x1, x2, 10)
        inst_out = 32'b000000001010_00010_000_00001_0010011;
        #10;

        // 🔹 Load (LW x1, 0(x2))
        inst_out = 32'b000000000000_00010_010_00001_0000011;
        #10;

        // 🔹 S-type (SW x3, 4(x2))
        inst_out = 32'b0000000_00011_00010_010_00100_0100011;
        #10;

        // 🔹 B-type (BEQ x1, x2, offset)
        inst_out = 32'b0000000_00010_00001_000_00010_1100011;
        #10;

        // 🔹 U-type (LUI x1, 0x12345)
        inst_out = 32'h123450B7;
        #10;

        // 🔹 J-type (JAL x1, offset)
        inst_out = 32'b00000000000100000000_00001_1101111;
        #10;

        // 🔹 ECALL
        inst_out = 32'b000000000000_00000_000_00000_1110011;
        #10;

        // 🔹 EBREAK
        inst_out = 32'b000000000001_00000_000_00000_1110011;
        #10;

        // 🔹 MRET
        inst_out = 32'b001100000010_00000_000_00000_1110011;
        #10;

        // 🔹 CSR instruction
        inst_out = 32'b000000000001_00000_001_00001_1110011;
        #10;

        // 🔹 Illegal instruction
        inst_out = 32'b11111111111111111111111111111111;
        #10;

        // 🔹 Stall condition
        stall_id = 1;
        inst_out = 32'h00000013; // NOP
        #10;

        $display("Test Completed");
        $finish;

    end

endmodule