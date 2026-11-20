// Async assert, synchronous deassert reset synchronizer
module rst_sync #(
    parameter int unsigned STAGES = 2   // must be >= 2
) (
    input  logic clk_i,
    input  logic rst_ni,
    output logic rst_no
);
    logic [STAGES-1:0] q;

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) q <= '0;
        else         q <= {q[STAGES-2:0], 1'b1};
    end

    assign rst_no = q[STAGES-1];
endmodule
