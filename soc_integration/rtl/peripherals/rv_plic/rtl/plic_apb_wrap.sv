// plic_apb_wrap.sv
// APB-to-TLUL wrapper for rv_plic
// Translates APB slave protocol to TileLink-UL host protocol
//
// TLUL parameters (from top_pkg.sv):
//   TL_AW=32, TL_DW=32, TL_AIW=8, TL_SZW=2, TL_AUW=16, TL_DUW=16, TL_DBW=4

module plic_apb_wrap #(
    parameter int N_SOURCE = 32,
    parameter int N_TARGET = 1,
    parameter int MAX_PRIO = 7
)(
    input  logic        clk_i,
    input  logic        rst_ni,

    // APB slave interface
    input  logic [31:0] paddr_i,
    input  logic [31:0] pwdata_i,
    input  logic        pwrite_i,
    input  logic        psel_i,
    input  logic        penable_i,
    output logic [31:0] prdata_o,
    output logic        pready_o,
    output logic        pslverr_o,

    // Interrupt sources — from all peripherals
    input  logic [N_SOURCE-1:0] intr_src_i,

    // Interrupt output to core
    output logic                            irq_o,
    output logic [$clog2(N_SOURCE+1)-1:0]  irq_id_o
);

    import tlul_pkg::*;

    // ----------------------------------------------------------------
    // TLUL signals
    // ----------------------------------------------------------------
    tl_h2d_t tl_h2d;
    tl_d2h_t tl_d2h;

    // ----------------------------------------------------------------
    // State machine
    // ----------------------------------------------------------------
    typedef enum logic [1:0] {
        IDLE     = 2'd0,
        TL_REQ   = 2'd1,
        TL_WAIT  = 2'd2,
        APB_DONE = 2'd3
    } state_t;

    state_t state;

    // Latched APB request
    logic [31:0] paddr_lat;
    logic [31:0] pwdata_lat;
    logic        pwrite_lat;

    // Latched TLUL response
    logic [31:0] rdata_lat;
    logic        error_lat;

    // ----------------------------------------------------------------
    // TLUL request — combinational
    // a_size = 2 → 2^2 = 4 bytes (32-bit access)
    // a_address = PLIC offset (lower 12 bits of APB address)
    // ----------------------------------------------------------------
    always_comb begin
        tl_h2d           = '0;
        tl_h2d.d_ready   = (state == TL_REQ) || (state == TL_WAIT);
        tl_h2d.a_valid   = (state == TL_REQ);
        tl_h2d.a_opcode  = pwrite_lat ? PutFullData : Get;
        tl_h2d.a_param   = 3'h0;
        tl_h2d.a_size    = 2'h2;
        tl_h2d.a_source  = 8'h0;
        tl_h2d.a_address = {20'h0, paddr_lat[11:0]};
        tl_h2d.a_mask    = 4'hF;
        tl_h2d.a_data    = pwdata_lat;
        tl_h2d.a_user    = 16'h0;
    end

    // ----------------------------------------------------------------
    // State machine — sequential
    // ----------------------------------------------------------------
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            state      <= IDLE;
            paddr_lat  <= '0;
            pwdata_lat <= '0;
            pwrite_lat <= 1'b0;
            rdata_lat  <= '0;
            error_lat  <= 1'b0;
            prdata_o   <= '0;
            pready_o   <= 1'b0;
            pslverr_o  <= 1'b0;
        end else begin
            pready_o  <= 1'b0;
            pslverr_o <= 1'b0;

            unique case (state)

                // Wait for APB ACCESS phase (PSEL & PENABLE both asserted)
                IDLE: begin
                    if (psel_i && penable_i) begin
                        paddr_lat  <= paddr_i;
                        pwdata_lat <= pwdata_i;
                        pwrite_lat <= pwrite_i;
                        state      <= TL_REQ;
                    end
                end

                // Drive TLUL a_valid, wait for a_ready from PLIC
                TL_REQ: begin
                    if (tl_d2h.a_ready) begin
                        if (tl_d2h.d_valid) begin
                            // PLIC responded in same cycle as accepting request
                            rdata_lat <= tl_d2h.d_data;
                            error_lat <= tl_d2h.d_error;
                            state     <= APB_DONE;
                        end else begin
                            // Wait for PLIC response
                            state <= TL_WAIT;
                        end
                    end
                end

                // Request accepted, wait for PLIC d_valid response
                TL_WAIT: begin
                    if (tl_d2h.d_valid) begin
                        rdata_lat <= tl_d2h.d_data;
                        error_lat <= tl_d2h.d_error;
                        state     <= APB_DONE;
                    end
                end

                // Assert PREADY for one cycle to complete APB transaction
                APB_DONE: begin
                    prdata_o  <= rdata_lat;
                    pslverr_o <= error_lat;
                    pready_o  <= 1'b1;
                    state     <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

    // ----------------------------------------------------------------
    // rv_plic instantiation
    // irq_o and irq_id_o are SV unpacked arrays — handle via intermediate
    // ----------------------------------------------------------------
    localparam int SRCW = $clog2(N_SOURCE + 1);  // = 6 for N_SOURCE=32

    logic          irq_int    [N_TARGET];
    logic [SRCW-1:0] irq_id_int [N_TARGET];

    assign irq_o    = irq_int[0];
    assign irq_id_o = irq_id_int[0];

    rv_plic #(
        .N_SOURCE (N_SOURCE),
        .N_TARGET (N_TARGET),
        .MAX_PRIO (MAX_PRIO)
    ) i_rv_plic (
        .clk_i,
        .rst_ni,
        .tl_i       (tl_h2d),
        .tl_o       (tl_d2h),
        .intr_src_i (intr_src_i),
        .irq_o      (irq_int),
        .irq_id_o   (irq_id_int)
    );

endmodule
