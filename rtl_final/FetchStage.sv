//=============================================================
// fetch_stage.sv
//
// Fetch Stage
//   - Program Counter
//   - Instruction Fetch Unit
//   - Prefetch Buffer
//
//=============================================================

`include "header.vh"
`include "Pc.v"
`include "InstructionFetchUnit.v"
`include "PrefetchBuffer.v"

module FetchStage #(
    parameter int ADDR_WIDTH = `PC_WIDTH,
    parameter int DATA_WIDTH = `PC_WIDTH,
    parameter int PC_SRC_W   = `PC_SRC_WIDTH
)(
    //---------------------------------------------------------
    // Global
    //---------------------------------------------------------
    input  logic                    clk,
    input  logic                    rst_n,

    //---------------------------------------------------------
    // PC Control
    //---------------------------------------------------------
    input  logic [PC_SRC_W-1:0]     pc_src,
    input  logic                    pc_freeze,

    input  logic [ADDR_WIDTH-1:0]   pc_target,
    input  logic [ADDR_WIDTH-1:0]   jalr_pc,
    input  logic [ADDR_WIDTH-1:0]   mret_pc,
    input  logic [ADDR_WIDTH-1:0]   trap_pc,

    //---------------------------------------------------------
    // Decode / IF-ID Interface
    //---------------------------------------------------------
    input  logic                    if_id_stall,

    output logic [DATA_WIDTH-1:0]   instr_out,
    output logic [ADDR_WIDTH-1:0]   pc_out,

    output logic                    buffer_empty,
    output logic                    buffer_full,

    //---------------------------------------------------------
    // AXI4-Lite Interface
    //---------------------------------------------------------
    input  logic                    flush_i,
    input  logic                    flush_buffer,
    output logic [ADDR_WIDTH-1:0]   i_axi_araddr,
    output logic                    i_axi_arvalid,
    input  logic                    i_axi_arready,

    input  logic [DATA_WIDTH-1:0]   i_axi_rdata,
    input  logic [1:0]              i_axi_rresp,
    input  logic                    i_axi_rvalid,
    output logic                    i_axi_rready,

    //---------------------------------------------------------
    // Status
    //---------------------------------------------------------
    output logic                    stall_i,
    output logic                    instruction_access_fault,

    output logic [ADDR_WIDTH-1:0]   pc_next_in,
    output logic [ADDR_WIDTH-1:0]   pc_current
);

    //---------------------------------------------------------
    // Internal Signals
    //---------------------------------------------------------
    logic [ADDR_WIDTH-1:0] pc_current_fetched;
    logic [DATA_WIDTH-1:0] instr_fetch_out;
    logic fetch_valid;
    logic read_enable;
    //---------------------------------------------------------
    // Generate Read Enable
    //---------------------------------------------------------
    assign read_enable = ~if_id_stall;

    //=========================================================
    // Program Counter
    //=========================================================

    Pc #(
        .PC_WIDTH(ADDR_WIDTH)
    ) u_pc_reg (

        .clk         (clk),
        .rst_n       (rst_n),

        .pc_src      (pc_src),
        .pc_freeze   (pc_freeze),
        .buffer_full (buffer_full),

        .pc_target   (pc_target),
        .jalr_pc     (jalr_pc),
        .mret_pc     (mret_pc),
        .trap_pc     (trap_pc),

        .pc_current  (pc_current),
        .pc_next_in  (pc_next_in)
    );

    //=========================================================
    // Instruction Fetch Unit
    //=========================================================

    InstructionFetchUnit #(
        .ADDR_WIDTH  (ADDR_WIDTH),
        .DATA_WIDTH  (DATA_WIDTH),
        .STATE_WIDTH (2)
    ) u_inst_fetch (

        .clk        (clk),
        .rst_n      (rst_n),

        .pc_current (pc_current),
        .flush_i    (flush_i),
        .pc_freeze  (pc_freeze),

        //---------------- AXI Read Address ----------------

        .axi_araddr  (i_axi_araddr),
        .axi_arvalid (i_axi_arvalid),
        .axi_arready (i_axi_arready),

        //---------------- AXI Read Data -------------------

        .axi_rdata   (i_axi_rdata),
        .axi_rresp   (i_axi_rresp),
        .axi_rvalid  (i_axi_rvalid),
        .axi_rready  (i_axi_rready),

        //---------------- Outputs -------------------------

        .instr_fetch_out (instr_fetch_out),
        .pc_current_o    (pc_current_fetched),
        .fetch_valid     (fetch_valid),

        .stall_i (stall_i),

        .instruction_access_fault (instruction_access_fault)
    );

    //=========================================================
    // Prefetch Buffer
    //=========================================================

    PrefetchBuffer #(
    .DATA_WIDTH(`DATA_WIDTH),
    .FIFO_DEPTH(`PREFETCH_DEPTH),
    .PTR_WIDTH(`PREFETCH_PTR_WIDTH)
    ) u_prefetch_buffer (


        .clk              (clk),
        .rst_n            (rst_n),
        .flush_buffer     (flush_buffer),

        .PC_Current       (pc_current_fetched),
        .instr_fetch_out  (instr_fetch_out),
        .fetch_valid      (fetch_valid),

        .read_enable      (read_enable),

        .Buffer_full      (buffer_full),
        .Buffer_Empty_in  (buffer_empty),

        .inst_out_in      (instr_out),
        .PC_out_in        (pc_out)
    );

endmodule
