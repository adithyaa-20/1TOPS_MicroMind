//////////////////////////////////////////     PC BLOCK (TOP)   ///////////////////////////////////////////

module pc (
    input  wire        clk,
    input  wire        rst,

    input  wire        pc_freeze,
    input  wire        buffer_full,

    input  wire [31:0] mret_pc,
    input  wire [31:0] trap_pc,
    input  wire [31:0] pc_target,
    input  wire [31:0] jalr_pc,

    input  wire [2:0]  pc_src,

    output wire [31:0] pc_current,
    output wire [31:0] pc_next
);

    wire [31:0] pc_in;
    wire        newpc_freeze;

    or_gate U1 (
        .pc_freeze    (pc_freeze),
        .buffer_full  (buffer_full),
        .newpc_freeze (newpc_freeze)
    );

    pc_mux U2 (
        .mret_pc   (mret_pc),
        .trap_pc   (trap_pc),
        .pc_next   (pc_next),
        .pc_target (pc_target),
        .jalr_pc   (jalr_pc),
        .pc_src    (pc_src),
        .pc_in     (pc_in)
    );

    pc_reg U3 (
        .clk          (clk),
        .rst          (rst),
        .newpc_freeze (newpc_freeze),
        .pc_in        (pc_in),
        .pc_current   (pc_current)
    );

    pc_adder U4 (
        .rst        (rst),
        .pc_current (pc_current),
        .pc_next    (pc_next)
    );

endmodule


//////////////////////////////////////////     OR GATE          ///////////////////////////////////////////

module or_gate (
    input  wire pc_freeze,
    input  wire buffer_full,
    output wire newpc_freeze
);

    assign newpc_freeze = pc_freeze | buffer_full;

endmodule


//////////////////////////////////////////     PC MUX           ///////////////////////////////////////////

module pc_mux (
    input  wire [31:0] mret_pc,
    input  wire [31:0] trap_pc,
    input  wire [31:0] pc_next,
    input  wire [31:0] pc_target,
    input  wire [31:0] jalr_pc,
    input  wire [2:0]  pc_src,
    output reg  [31:0] pc_in
);

    always @(*) begin
        case (pc_src)
            3'b000: pc_in = pc_next;
            3'b001: pc_in = pc_target;
            3'b010: pc_in = jalr_pc;
            3'b011: pc_in = mret_pc;
            3'b100: pc_in = trap_pc;
            default: pc_in = pc_next;
        endcase
    end

endmodule


//////////////////////////////////////////     PC REGISTER      ///////////////////////////////////////////

module pc_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        newpc_freeze,
    input  wire [31:0] pc_in,
    output reg  [31:0] pc_current
);

    always @(posedge clk or negedge rst) begin
        if (!rst)
            pc_current <= 32'h00000000;
        else if (!newpc_freeze)
            pc_current <= pc_in;
    end

endmodule


//////////////////////////////////////////     PC + 4 ADDER     ///////////////////////////////////////////

module pc_adder (
    input  wire [31:0] pc_current,
    output wire [31:0] pc_next
);

   assign pc_next = rst ? 32'h00000000 : (pc_current + 32'd4);

endmodule
