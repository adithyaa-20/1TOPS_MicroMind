module RegisterFile #(
    parameter WIDTH  = 32,
    parameter ADDR_W = 5
)(
    input                  clk,
    input                  rst_n,
    input                  reg_wr,

    input  [ADDR_W-1:0]    rs1,
    input  [ADDR_W-1:0]    rs2,
    input  [ADDR_W-1:0]    rd,

    input  [WIDTH-1:0]     wd,

    output [WIDTH-1:0]     rd1,
    output [WIDTH-1:0]     rd2
);

    reg [WIDTH-1:0] reg_file [0:31];

    integer k;

    assign rd1 = (rs1 == 0) ? {WIDTH{1'b0}} : reg_file[rs1];
    assign rd2 = (rs2 == 0) ? {WIDTH{1'b0}} : reg_file[rs2];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (k = 0; k < 32; k = k + 1)
                reg_file[k] <= {WIDTH{1'b0}};
        end
        else if (reg_wr && (rd != 0)) begin
            reg_file[rd] <= wd;
        end
    end

endmodule

