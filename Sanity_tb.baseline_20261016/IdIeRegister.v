module IdIeRegister #(
    parameter OP_CODE_W    = 7,
    parameter FN_3_W       = 3,
    parameter RESULT_SRC_W = 3,
    parameter ALU_CTRL_W   = 6,
    parameter DATA_W       = 32,
    parameter RD_W         = 5,
    parameter CSR_ADDR_W   = 12
)(
    input  wire [OP_CODE_W-1:0]    op_code_id,
    input  wire [FN_3_W-1:0]       fn_3_id,
    input  wire [RESULT_SRC_W-1:0] result_src_id,
    input  wire                    mem_wr_id,
    input  wire                    mem_r_id,
    input  wire [ALU_CTRL_W-1:0]   alu_ctrl_id,
    input  wire                    alu_src_id,
    input  wire                    reg_wr_id,
    input  wire [DATA_W-1:0]       rd_1_id,
    input  wire [DATA_W-1:0]       rd_2_id,
    input  wire [RD_W-1:0]         rd_id,
    input  wire [DATA_W-1:0]       csr_rdata_id,
    input  wire [DATA_W-1:0]       pc_out_id,
    input  wire [DATA_W-1:0]       imm_ex_id,
    input  wire [DATA_W-1:0]       pc_next_id,
    input  wire                    fw_1_id,          // NEW
    input  wire                    fw_2_id,          // NEW
    input  wire [CSR_ADDR_W-1:0]   csr_addr_id_in,   // NEW
    input  wire                    csr_enable_id_in, // NEW

    input  wire                    clk,
    input  wire                    rst_n,
    input  wire                    id_ie_flush,
    input  wire                    id_ie_stall,

    // NEW: combinational trap-taken for the instruction currently sitting
    // in IE this cycle (from TrapHandler). A trapping instruction must be
    // precise -- it must NOT be allowed to commit its register-file write
    // on the same cycle the trap is taken, even though reg_wr_ie is still
    // asserted and id_ie_stall is 0. Without this, e.g. a misaligned JALR
    // still writes rd = pc+4 the same edge mepc/mcause/mtval latch,
    // violating the precise-exception requirement (see misalign1-jalr-01).
    input  wire                    trap_taken,       // NEW

    output reg  [OP_CODE_W-1:0]    op_code_ie,
    output reg  [FN_3_W-1:0]       fn_3_ie,
    output reg  [RESULT_SRC_W-1:0] result_src_ie,
    output reg                     mem_wr_ie,
    output reg                     mem_r_ie,
    output reg  [ALU_CTRL_W-1:0]   alu_ctrl_ie,
    output reg                     alu_src_ie,
    output reg                     reg_wr_ie,
    output reg  [DATA_W-1:0]       rd_1_ie,
    output reg  [DATA_W-1:0]       rd_2_ie,
    output reg  [RD_W-1:0]         rd_ie,
    output reg  [DATA_W-1:0]       csr_rdata_ie,
    output reg  [DATA_W-1:0]       pc_out_ie,
    output reg  [DATA_W-1:0]       imm_ex_ie,
    output reg  [DATA_W-1:0]       pc_next_ie,
    output reg                     fw_1_ie,          // NEW
    output reg                     fw_2_ie,          // NEW
    output reg  [CSR_ADDR_W-1:0]   csr_addr_ie,      // NEW
    output reg                     csr_enable_ie,    // NEW
    // Qualified single-cycle register-file commit pulse. reg_wr_ie is
    // a HELD control bit - it stays asserted for every cycle a
    // multi-cycle op (MUL/DIV busy, load/store AXI FSM) sits parked
    // here, most of which do NOT yet have a valid result. The one
    // cycle guaranteed valid is the cycle id_ie_stall reads 0 again
    // while this instruction is still resident here -- AND that cycle
    // must not also be the cycle this same instruction traps, since a
    // trapping instruction may not commit any architectural state.
    output wire                    reg_wr_commit
);

assign reg_wr_commit = reg_wr_ie & ~id_ie_stall & ~trap_taken;   // FIXED

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        op_code_ie    <= {OP_CODE_W{1'b0}};
        fn_3_ie       <= {FN_3_W{1'b0}};
        result_src_ie <= {RESULT_SRC_W{1'b0}};
        mem_wr_ie     <= 1'b0;
        mem_r_ie      <= 1'b0;
        alu_ctrl_ie   <= {ALU_CTRL_W{1'b0}};
        alu_src_ie    <= 1'b0;
        reg_wr_ie     <= 1'b0;
        rd_1_ie       <= {DATA_W{1'b0}};
        rd_2_ie       <= {DATA_W{1'b0}};
        rd_ie         <= {RD_W{1'b0}};
        csr_rdata_ie  <= {DATA_W{1'b0}};      // NEW
        pc_out_ie     <= {DATA_W{1'b0}};
        imm_ex_ie     <= {DATA_W{1'b0}};
        pc_next_ie    <= {DATA_W{1'b0}};
        fw_1_ie       <= 1'b0;                        // NEW
        fw_2_ie       <= 1'b0;                        // NEW
        csr_addr_ie   <= {CSR_ADDR_W{1'b0}};          // NEW
        csr_enable_ie <= 1'b0;                        // NEW
    end
    else if (id_ie_flush) begin
        op_code_ie    <= {OP_CODE_W{1'b0}};
        fn_3_ie       <= {FN_3_W{1'b0}};
        result_src_ie <= {RESULT_SRC_W{1'b0}};
        mem_wr_ie     <= 1'b0;
        mem_r_ie      <= 1'b0;
        alu_ctrl_ie   <= {ALU_CTRL_W{1'b0}};
        alu_src_ie    <= 1'b0;
        reg_wr_ie     <= 1'b0;
        rd_1_ie       <= {DATA_W{1'b0}};
        rd_2_ie       <= {DATA_W{1'b0}};
        rd_ie         <= {RD_W{1'b0}};
        csr_rdata_ie  <= {DATA_W{1'b0}};      // NEW
        pc_out_ie     <= {DATA_W{1'b0}};
        imm_ex_ie     <= {DATA_W{1'b0}};
        pc_next_ie    <= {DATA_W{1'b0}};
         fw_1_ie       <= 1'b0;                        // NEW
        fw_2_ie       <= 1'b0;                        // NEW
        csr_addr_ie   <= {CSR_ADDR_W{1'b0}};          // NEW
        csr_enable_ie <= 1'b0;                        // NEW
    end
    else if (!id_ie_stall) begin
        op_code_ie    <= op_code_id;
        fn_3_ie       <= fn_3_id;
        result_src_ie <= result_src_id;
        mem_wr_ie     <= mem_wr_id;
        mem_r_ie      <= mem_r_id;
        alu_ctrl_ie   <= alu_ctrl_id;
        alu_src_ie    <= alu_src_id;
        reg_wr_ie     <= reg_wr_id;
        rd_1_ie       <= rd_1_id;
        rd_2_ie       <= rd_2_id;
        rd_ie         <= rd_id;
        csr_rdata_ie  <= csr_rdata_id;        // NEW
        pc_out_ie     <= pc_out_id;
        imm_ex_ie     <= imm_ex_id;
        pc_next_ie    <= pc_next_id;
        fw_1_ie       <= fw_1_id;                     // NEW
        fw_2_ie       <= fw_2_id;                     // NEW
        csr_addr_ie   <= csr_addr_id_in;              // NEW
        csr_enable_ie <= csr_enable_id_in;            // NEW
    end
    else begin
        op_code_ie    <= op_code_ie;
        fn_3_ie       <= fn_3_ie;
        result_src_ie <= result_src_ie;
        mem_wr_ie     <= mem_wr_ie;
        mem_r_ie      <= mem_r_ie;
        alu_ctrl_ie   <= alu_ctrl_ie;
        alu_src_ie    <= alu_src_ie;
        reg_wr_ie     <= reg_wr_ie;
        rd_1_ie       <= rd_1_ie;
        rd_2_ie       <= rd_2_ie;
        rd_ie         <= rd_ie;
        csr_rdata_ie  <= csr_rdata_ie;        // NEW
        pc_out_ie     <= pc_out_ie;
        imm_ex_ie     <= imm_ex_ie;
        pc_next_ie    <= pc_next_ie;
        fw_1_ie       <= fw_1_ie;                     // NEW
        fw_2_ie       <= fw_2_ie;                     // NEW
        csr_addr_ie   <= csr_addr_ie;                 // NEW
        csr_enable_ie <= csr_enable_ie;               // NEW
    end
end

endmodule
