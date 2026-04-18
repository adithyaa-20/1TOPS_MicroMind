module program_counter #(
    parameter PC_WIDTH = 32
)(
    // Clock and Reset
    input  clk,
    input  rst,

    // Control Signals
    input  [2:0] pc_src,
    input  pc_freeze,
    input  buffer_full,

    // PC Source Inputs
    input  [PC_WIDTH-1:0] pc_target,
    input  [PC_WIDTH-1:0] jalr_pc,
    input  [PC_WIDTH-1:0] mret_pc,
    input  [PC_WIDTH-1:0] trap_pc,

    // Outputs
    output reg [PC_WIDTH-1:0] pc_current,
    output [PC_WIDTH-1:0] pc_next_in
);

    // --------------------------------------------------------------------
    // Internal Signals
    // --------------------------------------------------------------------
    reg [PC_WIDTH-1:0] new_pc;
    wire newpc_freeze;

    // --------------------------------------------------------------------
    // PC + 4 Incrementer
    // --------------------------------------------------------------------
    assign pc_next_in = pc_current + 4;

    // --------------------------------------------------------------------
    // Freeze Logic
    // --------------------------------------------------------------------
    assign newpc_freeze = pc_freeze | buffer_full;

    // --------------------------------------------------------------------
    // Next PC Selection (MUX)
    // --------------------------------------------------------------------
    always @(*) begin
        new_pc = pc_next_in;

       case (pc_src)
            `PC_NEXT   : new_pc = pc_next_in;
            `PC_TARGET : new_pc = pc_target;
            `PC_JALR   : new_pc = jalr_pc;
            `PC_MRET   : new_pc = mret_pc;
            `PC_TRAP   : new_pc = trap_pc;
            default    : new_pc = pc_next_in;
        endcase
    end

    // --------------------------------------------------------------------
    // PC Register
    // --------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst)
            pc_current <= {PC_WIDTH{1'b0}};
        else if (!newpc_freeze)
            pc_current <= new_pc;
    end

endmodule