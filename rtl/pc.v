///////////////////////////////////////////////////////////////////////////////
// Module      : Pc (Top Level)
// Author      : Bharath
// Description : Top-level PC block instantiating OR gate, MUX, Register,
//               and Adder submodules for RISC-V program counter logic.
// Reset       : Active-low asynchronous reset (rst_n)
// Revision    : 1.0
///////////////////////////////////////////////////////////////////////////////

module Pc #(
    parameter DATA_WIDTH = 32,
    parameter RESET_ADDR = 32'h00000000
)(
    input  wire                  clk,
    input  wire                  rst_n,         // active-low reset

    input  wire                  pc_freeze,
    input  wire                  buffer_full,

    input  wire [DATA_WIDTH-1:0] mret_pc,
    input  wire [DATA_WIDTH-1:0] trap_pc,
    input  wire [DATA_WIDTH-1:0] pc_target,
    input  wire [DATA_WIDTH-1:0] jalr_pc,

    input  wire [2:0]            pc_src,

    output wire [DATA_WIDTH-1:0] pc_current,
    output wire [DATA_WIDTH-1:0] pc_next
);

    // Internal wires
    wire [DATA_WIDTH-1:0] pc_in;
    wire                  newpc_freeze;

    // OR gate — combines pc_freeze and buffer_full
    OrGate U_OR_GATE (
        .pc_freeze    (pc_freeze),
        .buffer_full  (buffer_full),
        .newpc_freeze (newpc_freeze)
    );

    // PC MUX — selects next PC value based on pc_src
    PcMux #(
        .DATA_WIDTH (DATA_WIDTH)
    ) U_PC_MUX (
        .mret_pc   (mret_pc),
        .trap_pc   (trap_pc),
        .pc_next   (pc_next),
        .pc_target (pc_target),
        .jalr_pc   (jalr_pc),
        .pc_src    (pc_src),
        .pc_in     (pc_in)
    );

    // PC Register — holds current PC value
    PcReg #(
        .DATA_WIDTH (DATA_WIDTH),
        .RESET_ADDR (RESET_ADDR)
    ) U_PC_REG (
        .clk          (clk),
        .rst_n        (rst_n),
        .newpc_freeze (newpc_freeze),
        .pc_in        (pc_in),
        .pc_current   (pc_current)
    );

    // PC Adder — computes PC + 4
    PcAdder #(
        .DATA_WIDTH (DATA_WIDTH)
    ) U_PC_ADDER (
        .pc_current (pc_current),
        .pc_next    (pc_next)
    );

endmodule


///////////////////////////////////////////////////////////////////////////////
// Module      : OrGate
// Description : Combines pc_freeze and buffer_full to generate newpc_freeze.
//               Pure combinational logic.
// Revision    : 1.0
///////////////////////////////////////////////////////////////////////////////

module OrGate (
    input  wire pc_freeze,
    input  wire buffer_full,
    output wire newpc_freeze
);

    assign newpc_freeze = pc_freeze | buffer_full;

endmodule


///////////////////////////////////////////////////////////////////////////////
// Module      : PcMux
// Description : Selects the next PC input based on pc_src control signal.
//               Pure combinational logic — no latches.
// pc_src encoding:
//   3'b000 = pc_next   (normal sequential)
//   3'b001 = pc_target (branch)
//   3'b010 = jalr_pc   (JALR instruction)
//   3'b011 = mret_pc   (machine return)
//   3'b100 = trap_pc   (trap/exception)
// Revision    : 1.0
///////////////////////////////////////////////////////////////////////////////

module PcMux #(
    parameter DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] mret_pc,
    input  wire [DATA_WIDTH-1:0] trap_pc,
    input  wire [DATA_WIDTH-1:0] pc_next,
    input  wire [DATA_WIDTH-1:0] pc_target,
    input  wire [DATA_WIDTH-1:0] jalr_pc,
    input  wire [2:0]            pc_src,
    output reg  [DATA_WIDTH-1:0] pc_in
);

    always @(*) begin
        // Default assignment — prevents latch inference
        pc_in = {DATA_WIDTH{1'b0}};

        case (pc_src)
            3'b000:  pc_in = pc_next;
            3'b001:  pc_in = pc_target;
            3'b010:  pc_in = jalr_pc;
            3'b011:  pc_in = mret_pc;
            3'b100:  pc_in = trap_pc;
            default: pc_in = pc_next;   // safe fallback
        endcase
    end

endmodule


///////////////////////////////////////////////////////////////////////////////
// Module      : PcReg
// Description : Program counter register. Loads pc_in on rising clock edge.
//               Holds value when newpc_freeze is asserted (high).
//               Asynchronous active-low reset clears PC to RESET_ADDR.
// Revision    : 1.0
///////////////////////////////////////////////////////////////////////////////

module PcReg #(
    parameter DATA_WIDTH = 32,
    parameter RESET_ADDR = 32'h00000000
)(
    input  wire                  clk,
    input  wire                  rst_n,          // active-low async reset
    input  wire                  newpc_freeze,   // active-high freeze
    input  wire [DATA_WIDTH-1:0] pc_in,
    output reg  [DATA_WIDTH-1:0] pc_current
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            // Asynchronous reset — clear PC to reset address
            pc_current <= RESET_ADDR;
        else if (!newpc_freeze)
            // Load new PC only when not frozen
            pc_current <= pc_in;
        // else: hold current value when frozen (no explicit assignment needed)
    end

endmodule


///////////////////////////////////////////////////////////////////////////////
// Module      : PcAdder
// Description : Computes PC + 4 for sequential instruction fetch.
//               Purely combinational — no clock, no reset needed.
//               Reset is handled upstream in PcReg.
// Revision    : 1.0
///////////////////////////////////////////////////////////////////////////////

module PcAdder #(
    parameter DATA_WIDTH = 32,
    parameter PC_INCR    = 32'd4
)(
    input  wire [DATA_WIDTH-1:0] pc_current,
    output wire [DATA_WIDTH-1:0] pc_next
);

    assign pc_next = pc_current + PC_INCR;

endmodule