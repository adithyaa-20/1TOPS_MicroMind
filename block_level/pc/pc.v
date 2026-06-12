`ifndef HEADER_VH
`include "header.vh"
`endif
module program_counter #(
    parameter PC_WIDTH = `PC_WIDTH
)(
    // Clock and Reset
    input  wire clk,
    input  wire rst,
    // Control Signals
    input  wire [`PC_SRC_WIDTH-1:0] pc_src,
    input  wire pc_freeze,
    input  wire buffer_full,
    // PC Source Inputs
    input  wire [PC_WIDTH-1:0] pc_target,
    input  wire [PC_WIDTH-1:0] jalr_pc,
    input  wire [PC_WIDTH-1:0] mret_pc,
    input  wire [PC_WIDTH-1:0] trap_pc,
    // Outputs
    output reg  [PC_WIDTH-1:0] pc_current,
    output wire [PC_WIDTH-1:0] pc_next_in
);
    // ------------------------------------------------------------
    // Internal Signals
    // ------------------------------------------------------------
    reg  [PC_WIDTH-1:0] new_pc;
    wire newpc_freeze;
    // ------------------------------------------------------------
    // PC + 4 Incrementer
    // ------------------------------------------------------------
    assign pc_next_in = pc_current + 4;
    // ------------------------------------------------------------
    // Freeze Logic
    // ------------------------------------------------------------
    assign newpc_freeze = pc_freeze | buffer_full;
    // ------------------------------------------------------------
    // Next PC Selection (MUX)
    // ------------------------------------------------------------
    always @(*) begin
        case (pc_src)
            `PC_NEXT   : new_pc = pc_next_in; // sequential
            `PC_TARGET : new_pc = pc_target;  // branch/JAL
            `PC_JALR   : new_pc = jalr_pc;    // JALR
            `PC_MRET   : new_pc = mret_pc;    // return
            `PC_TRAP   : new_pc = trap_pc;    // trap
            default    : new_pc = pc_next_in;
        endcase
    end
    // ------------------------------------------------------------
    // PC Register (SYNCHRONOUS RESET)
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (rst)
            pc_current <= {PC_WIDTH{1'b0}};
        else if (!newpc_freeze)
            pc_current <= new_pc;
    end
endmodule
