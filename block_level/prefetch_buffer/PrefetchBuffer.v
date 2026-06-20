module PrefetchBuffer (
    input clk,
    input rst_n,

    input flush_buffer,

    input [31:0] PC_Current,
    input [31:0] instr_fetch_out,
    input fetch_valid,

    input read_enable,

    output Buffer_full,
    output Buffer_Empty_in,

    output reg [31:0] inst_out_in,
    output reg [31:0] PC_out_in
);

    reg [31:0] inst_fifo [0:3];
    reg [31:0] pc_fifo   [0:3];

    reg [1:0] wr_ptr;
    reg [1:0] rd_ptr;
    reg [2:0] count;

    wire fifo_write;
    wire fifo_read;

    assign fifo_write      = fetch_valid && !Buffer_full;
    assign fifo_read       = read_enable && !Buffer_Empty_in;

    assign Buffer_full     = (count == 3'd4);
    assign Buffer_Empty_in = (count == 3'd0);

    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            wr_ptr      <= 2'b00;
            rd_ptr      <= 2'b00;
            count       <= 3'b000;

            inst_out_in <= 32'b0;
            PC_out_in   <= 32'b0;
        end
        else if (flush_buffer)
        begin
            wr_ptr      <= 2'b00;
            rd_ptr      <= 2'b00;
            count       <= 3'b000;

            inst_out_in <= 32'b0;
            PC_out_in   <= 32'b0;
        end
        else
        begin

            if (fifo_write)
            begin
                inst_fifo[wr_ptr] <= instr_fetch_out;
                pc_fifo[wr_ptr]   <= PC_Current;

                wr_ptr <= wr_ptr + 1'b1;
            end

            if (fifo_read)
            begin
                inst_out_in <= inst_fifo[rd_ptr];
                PC_out_in   <= pc_fifo[rd_ptr];

                rd_ptr <= rd_ptr + 1'b1;
            end

            case ({fifo_write, fifo_read})

                2'b10 :
                    count <= count + 1'b1;

                2'b01 :
                    count <= count - 1'b1;

                2'b11 :
                    count <= count;

                default :
                    count <= count;

            endcase

        end
    end

endmodule
