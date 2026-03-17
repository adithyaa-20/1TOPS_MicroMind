module if_id_register(
    input  wire [31:0] instr_out_in,
    input  wire [31:0] pc_out_in,
    input  wire [31:0] pc_next_in,
    input  wire        buffer_empty_in,
    input  wire        rst,
    input  wire        clk,
    input  wire        if_id_flush_mux,
    input  wire        if_id_stall,

    output reg  [31:0] instr_out,
    output reg  [31:0] pc_out,
    output reg  [31:0] pc_next,
    output reg         buffer_empty,
    output wire [4:0]  instr_19_15,
    output wire [4:0]  instr_24_20
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        buffer_empty <= 1'b1;
        instr_out    <= 32'b0;
        pc_out       <= 32'b0;
        pc_next      <= 32'b0;
    end 
    else if (if_id_flush) begin
        buffer_empty <= 1'b1;
        instr_out    <= 32'b0;
        pc_out       <= 32'b0;
        pc_next      <= 32'b0;
    end
    else if (!if_id_stall) begin
        buffer_empty <= buffer_empty_in;
        instr_out    <= instr_out_in;
        pc_out       <= pc_out_in;
        pc_next      <= pc_next_in;
    end
end

assign instr_19_15 = instr_out[19:15];
assign instr_24_20 = instr_out[24:20];

endmodule