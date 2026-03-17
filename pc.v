//////////////////////////////////////////     PC BLOCK (TOP)   ///////////////////////////////////////////

module pc (
    input  wire        CLK,
    input  wire        RST,

    // Freeze control
    input  wire        PC_FREEZE,        // single bit
    input  wire        Buffer_full,      // single bit

    // PC source inputs
    input  wire [31:0] MRET_PC,
    input  wire [31:0] TRAP_PC,
    input  wire [31:0] PC_TARGET,
    input  wire [31:0] JALR_PC,

    // PC select control
    input  wire [2:0]  PC_SRC,

    // Outputs
    output wire [31:0] PC_Current,       // from PC REG
    output wire [31:0] PC_NEXT           // from adder (PC + 4)
);

    // Internal wires
    wire [31:0] pc_in;                   // MUX output → PC REG input
    wire        NEWPC_FREEZE;            // OR gate output

    // OR gate
    or_gate U1 (
        .PC_FREEZE     (PC_FREEZE),
        .Buffer_full   (Buffer_full),
        .NEWPC_FREEZE  (NEWPC_FREEZE)
    );

    // PC MUX — PC_NEXT feeds back from adder
    PC_MUX U2 (
        .MRET_PC   (MRET_PC),
        .TRAP_PC   (TRAP_PC),
        .PC_NEXT   (PC_NEXT),            // feedback from adder
        .PC_TARGET (PC_TARGET),
        .JALR_PC   (JALR_PC),
        .PC_SRC    (PC_SRC),
        .pc_in     (pc_in)
    );

    // PC Register
    PC_REG U3 (
        .CLK          (CLK),
        .RST          (RST),
        .NEWPC_FREEZE (NEWPC_FREEZE),
        .pc_in        (pc_in),
        .PC_Current   (PC_Current)
    );

    // PC + 4 Adder
    PC_ADDER U4 (
        .PC_Current (PC_Current),
        .PC_NEXT    (PC_NEXT)
    );

endmodule


//////////////////////////////////////////     OR GATE          ///////////////////////////////////////////

module or_gate (
    input  wire PC_FREEZE,
    input  wire Buffer_full,
    output wire NEWPC_FREEZE
);

    assign NEWPC_FREEZE = PC_FREEZE | Buffer_full;

endmodule


//////////////////////////////////////////     PC MUX           ///////////////////////////////////////////

module PC_MUX (
    input  wire [31:0] MRET_PC,
    input  wire [31:0] TRAP_PC,
    input  wire [31:0] PC_NEXT,          // PC + 4 from adder
    input  wire [31:0] PC_TARGET,
    input  wire [31:0] JALR_PC,
    input  wire [2:0]  PC_SRC,
    output reg  [31:0] pc_in
);

    always @(*) begin
        case (PC_SRC)
            3'b000: pc_in = PC_NEXT;     // PC + 4 (normal flow)
            3'b001: pc_in = PC_TARGET;   // branch target
            3'b010: pc_in = JALR_PC;     // JALR
            3'b011: pc_in = MRET_PC;     // return from trap
            3'b100: pc_in = TRAP_PC;     // trap handler
            default: pc_in = PC_NEXT;    // default = PC + 4
        endcase
    end

endmodule


//////////////////////////////////////////     PC REGISTER      ///////////////////////////////////////////

module PC_REG (
    input  wire        CLK,
    input  wire        RST,
    input  wire        NEWPC_FREEZE,     // hold when 1
    input  wire [31:0] pc_in,
    output reg  [31:0] PC_Current
);

    always @(posedge CLK or posedge RST) begin
        if (RST)
            PC_Current <= 32'h00000000;  // reset to 0
        else if (!NEWPC_FREEZE)          // only update when NOT frozen
            PC_Current <= pc_in;
        // if NEWPC_FREEZE = 1, PC holds its value (implicit)
    end

endmodule


//////////////////////////////////////////     PC + 4 ADDER     ///////////////////////////////////////////

module PC_ADDER (
    input  wire [31:0] PC_Current,
    output wire [31:0] PC_NEXT
);

    assign PC_NEXT = PC_Current + 32'd4;

endmodule