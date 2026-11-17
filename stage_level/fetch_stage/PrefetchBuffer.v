`include "header.vh"
module PrefetchBuffer #(
    parameter integer DATA_WIDTH = 32,
    parameter integer FIFO_DEPTH = 4,
    parameter integer PTR_WIDTH  = 2
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     flush_buffer,

    input  wire [DATA_WIDTH-1:0]    PC_Current,
    input  wire [DATA_WIDTH-1:0]    instr_fetch_out,

    input  wire                     fetch_valid,
    input  wire                     read_enable,

    output wire                     Buffer_full,
    output wire                     Buffer_Empty_in,

    output wire [DATA_WIDTH-1:0]    inst_out_in,   // wire, NOT reg
    output wire [DATA_WIDTH-1:0]    PC_out_in      // wire, NOT reg
);

    reg [DATA_WIDTH-1:0] inst_fifo [0:FIFO_DEPTH-1];
    reg [DATA_WIDTH-1:0] pc_fifo   [0:FIFO_DEPTH-1];

    reg [PTR_WIDTH-1:0] wr_ptr;
    reg [PTR_WIDTH-1:0] rd_ptr;
    reg [PTR_WIDTH:0]   count;

    wire fifo_write;
    wire fifo_read;

    assign fifo_write = fetch_valid && !Buffer_full;
    assign fifo_read  = read_enable && !Buffer_Empty_in;

    assign Buffer_full     = (count == FIFO_DEPTH);
    assign Buffer_Empty_in = (count == 0);

    // ---- combinational FWFT read port (the fix) ----
    assign inst_out_in = inst_fifo[rd_ptr];
    assign PC_out_in   = pc_fifo[rd_ptr];

    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            wr_ptr <= {PTR_WIDTH{1'b0}};
            rd_ptr <= {PTR_WIDTH{1'b0}};
            count  <= {(PTR_WIDTH+1){1'b0}};
            // NOTHING here for inst_out_in / PC_out_in
        end
        else if (flush_buffer)
        begin
            wr_ptr <= {PTR_WIDTH{1'b0}};
            rd_ptr <= {PTR_WIDTH{1'b0}};
            count  <= {(PTR_WIDTH+1){1'b0}};
            // NOTHING here either
        end
        else
        begin
            if (fifo_write)
            begin
                inst_fifo[wr_ptr] <= instr_fetch_out;
                pc_fifo[wr_ptr]   <= PC_Current;
                wr_ptr            <= wr_ptr + 1'b1;
            end

            if (fifo_read)
            begin
                rd_ptr <= rd_ptr + 1'b1;
                // NOTHING else here — no inst_out_in/PC_out_in assignment
            end

            case ({fifo_write,fifo_read})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                2'b11: count <= count;
                default: count <= count;
            endcase
        end
    end

endmodule

