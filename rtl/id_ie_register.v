module id_ie_register(
    input  wire [6:0]  op_code_id,
    input  wire [2:0]  fn_3_id,
    input  wire [2:0]  result_src_id,
    input  wire        mem_wr_id,
    input  wire        mem_r_id,
    input  wire [5:0]  alu_ctrl_id,
    input  wire        alu_src_id,
    input  wire        reg_wr,
    input  wire [31:0] rd_1_id,
    input  wire [31:0] rd_2_id,
    input  wire [4:0]  rd,
    input  wire [31:0] pc_out,
    input  wire [31:0] imm_ex,
    input  wire [31:0] pc_next,
    input  wire        clk,
    input  wire        rst,
    input  wire        id_ie_flush,
    output reg  [6:0]  op_code_ie,
    output reg  [2:0]  fn_3_ie,
    output reg  [2:0]  result_src_ie,
    output reg         mem_wr_ie,
    output reg         mem_r_ie,
    output reg  [5:0]  alu_ctrl_ie,
    output reg         alu_src_ie,
    output reg         reg_wr_ie,
    output reg  [31:0] rd_1_ie,
    output reg  [31:0] rd_2_ie,
    output reg  [4:0]  rd_ie,        
    output reg  [31:0] pc_out_ie,
    output reg  [31:0] imm_ex_ie,
    output reg  [31:0] pc_next_ie
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        op_code_ie    <= 7'b0;
        fn_3_ie       <= 3'b0;
        result_src_ie <= 3'b0;
        mem_wr_ie     <= 1'b0;
        mem_r_ie      <= 1'b0;
        alu_ctrl_ie   <= 6'b0;
        alu_src_ie    <= 1'b0;
        reg_wr_ie     <= 1'b0;
        rd_1_ie       <= 32'b0;
        rd_2_ie       <= 32'b0;
        rd_ie         <= 5'b0;
        pc_out_ie     <= 32'b0;
        imm_ex_ie     <= 32'b0;
        pc_next_ie    <= 32'b0;
    end

    else if (id_ie_flush_mux) begin      // Clears all the values
        op_code_ie    <= 6'b0;
        fn_3_ie       <= 3'b0;
        result_src_ie <= 3'b0;
        mem_wr_ie     <= 1'b0;
        mem_r_ie      <= 1'b0;
        alu_ctrl_ie   <= 6'b0;
        alu_src_ie    <= 1'b0;
        reg_wr_ie     <= 1'b0;
        rd_1_ie       <= 32'b0;
        rd_2_ie       <= 32'b0;
        rd_ie         <= 5'b0;
        pc_out_ie     <= 32'b0;
        imm_ex_ie     <= 32'b0;
        pc_next_ie    <= 32'b0;
    end

    else begin                            //Transfers ID stage outputs to EX stage
        op_code_ie    <= op_code_id;
        fn_3_ie       <= fn_3_id;
        result_src_ie <= result_src_id;
        mem_wr_ie     <= mem_wr_id;
        mem_r_ie      <= mem_r_id;
        alu_ctrl_ie   <= alu_ctrl_id;
        alu_src_ie    <= alu_src_id;
        reg_wr_ie     <= reg_wr;
        rd_1_ie       <= rd_1_id;
        rd_2_ie       <= rd_2_id;
        rd_ie         <= rd;       
        pc_out_ie     <= pc_out;
        imm_ex_ie     <= imm_ex;
        pc_next_ie    <= pc_next;
    end
end
endmodule