`ifndef HEADER_VH
`include "header.vh"
`endif

module program_counter #(
    parameter PC_WIDTH = `PC_SRC_WIDTH'd32    // ← using PC_SRC_WIDTH from header
)(
    // Clock and Reset
    input  clk,
    input  rst,

    // Control Signals
    input  [`PC_SRC_WIDTH-1:0] pc_src,        // ← width driven by header define
    input  pc_freeze,
    input  buffer_full,

    // PC Source Inputs
    input  [PC_WIDTH-1:0] pc_target,
    input  [PC_WIDTH-1:0] jalr_pc,
    input  [PC_WIDTH-1:0] mret_pc,
    input  [PC_WIDTH-1:0] trap_pc,

    // Outputs
    output reg [PC_WIDTH-1:0] pc_current,
    output     [PC_WIDTH-1:0] pc_next_in
);

    // --------------------------------------------------------------------
    // Internal Signals
    // --------------------------------------------------------------------
    reg  [PC_WIDTH-1:0] new_pc;
    wire                newpc_freeze;

    // --------------------------------------------------------------------
    // PC + 4 Incrementer
    // --------------------------------------------------------------------
    assign pc_next_in = pc_current + 4;

    // --------------------------------------------------------------------
    // Freeze Logic
    // --------------------------------------------------------------------
    assign newpc_freeze = pc_freeze | buffer_full;

    // --------------------------------------------------------------------
    // Next PC Selection (MUX) — using defines from defines.vh
    // --------------------------------------------------------------------
    always @(*) begin
        new_pc = pc_next_in;                  // default

        case (pc_src)
            `PC_NEXT   : new_pc = pc_next_in; // 3'b000 — sequential fetch
            `PC_TARGET : new_pc = pc_target;  // 3'b001 — branch/JAL target
            `PC_JALR   : new_pc = jalr_pc;    // 3'b010 — JALR target
            `PC_MRET   : new_pc = mret_pc;    // 3'b011 — machine return
            `PC_TRAP   : new_pc = trap_pc;    // 3'b100 — trap/exception handler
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
