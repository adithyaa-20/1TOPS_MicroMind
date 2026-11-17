module IfIdRegister #(
    parameter INSTR_W = 32,
    parameter PC_W    = 32
)(
    input  wire [INSTR_W-1:0] instr_out_in,
    input  wire [PC_W-1:0]    pc_out_in,
    input  wire [PC_W-1:0]    pc_next_in,
    input  wire               buffer_empty_in,
    input  wire               rst_n,
    input  wire               clk,
    input  wire               if_id_flush_mux,
    input  wire               if_id_stall,

    output reg  [INSTR_W-1:0] instr_out,
    output reg  [PC_W-1:0]    pc_out,
    output reg  [PC_W-1:0]    pc_next,
    output reg                buffer_empty,
    output wire [4:0]         instr_19_15,
    output wire [4:0]         instr_24_20
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        buffer_empty <= 1'b1;
        instr_out    <= 32'h00000013; // RISC-V NOP (addi x0, x0, 0)
        pc_out       <= {PC_W{1'b0}};
        pc_next      <= {PC_W{1'b0}};
    end
    else if (if_id_flush_mux) begin
        buffer_empty <= 1'b1;
        instr_out    <= 32'h00000013; // NOP on pipeline flush
        pc_out       <= {PC_W{1'b0}};
        pc_next      <= {PC_W{1'b0}};
    end
    else if (!if_id_stall) begin
        if (buffer_empty_in) begin
            // Prefetch buffer has no valid data: bubble.
            // Do NOT advance pc_out/pc_next here — nothing retired this cycle.
            buffer_empty <= 1'b1;
            instr_out    <= 32'h00000013;
            // pc_out, pc_next intentionally hold previous value
        end else begin
            // Valid data present: latch instruction and its PC together
            buffer_empty <= buffer_empty_in;
            instr_out    <= instr_out_in;
            pc_out       <= pc_out_in;
            pc_next      <= pc_next_in;
            pc_next      <= pc_out_in + 4;
        end
    end // <-- Added missing end for 'always' block
end

assign instr_19_15 = instr_out[19:15];
assign instr_24_20 = instr_out[24:20];

endmodule
