`include "header.vh"
module Pc #(
    parameter PC_WIDTH = `PC_WIDTH
)(
    // Clock and active-low reset
    input  wire clk,
    input  wire rst_n,

    // PC control signals
    input  wire [`PC_SRC_WIDTH-1:0] pc_src,
    input  wire pc_freeze,
    input  wire buffer_full,

    // Possible next PC values
    input  wire [PC_WIDTH-1:0] pc_target,
    input  wire [PC_WIDTH-1:0] jalr_pc,
    input  wire [PC_WIDTH-1:0] mret_pc,
    input  wire [PC_WIDTH-1:0] trap_pc,

    // Current PC and PC + 4
    output reg  [PC_WIDTH-1:0] pc_current,
    output wire [PC_WIDTH-1:0] pc_next_in
);

    // Holds the selected next PC value
    reg  [PC_WIDTH-1:0] new_pc;

    // Stops the PC from updating when required
    wire newpc_freeze;

    // Next sequential instruction address
    assign pc_next_in = pc_current + 4;

    // Freeze the PC if either the pipeline requests it
    // or the prefetch buffer is already full
    assign newpc_freeze = pc_freeze | buffer_full;

    // Select the source of the next PC
    always @(*) begin
        case (pc_src)
            `PC_NEXT_IN   : new_pc = pc_next_in; // Normal sequential execution
            `PC_TARGET : new_pc = pc_target;  // Branch or JAL target
            `JALR_PC   : new_pc = jalr_pc;    // JALR target
            `MRET_PC   : new_pc = mret_pc;    // Return from interrupt
            `TRAP_PC   : new_pc = trap_pc;    // Trap/exception handler
            default    : new_pc = pc_next_in; // Safe default
        endcase
    end

    // PC register



    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc_current <= {PC_WIDTH{1'b0}};
        else if (!newpc_freeze)
            pc_current <= new_pc;
    end

endmodule

