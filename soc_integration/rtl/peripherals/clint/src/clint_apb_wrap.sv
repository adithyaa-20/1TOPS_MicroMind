// clint_apb_wrap.sv
// APB wrapper for CLINT (Core-Local Interrupt Controller)
// Translates APB to register_interface (reg_req_t/reg_rsp_t)
//
// CLINT parameters (from clint_reg_pkg.sv):
//   NumCores = 2, BlockAw = 16

`include "register_interface/typedef.svh"
`include "register_interface/assign.svh"

module clint_apb_wrap (
    input  logic        clk_i,
    input  logic        rst_ni,
    input  logic        testmode_i,
    input  logic        rtc_i,       // Real-time clock (e.g. 32.768 kHz)

    // APB slave interface
    input  logic [31:0] paddr_i,
    input  logic [31:0] pwdata_i,
    input  logic        pwrite_i,
    input  logic        psel_i,
    input  logic        penable_i,
    output logic [31:0] prdata_o,
    output logic        pready_o,
    output logic        pslverr_o,

    // CLINT outputs — one signal per core (NumCores=2)
    output logic [1:0]  timer_irq_o,  // Machine timer interrupt (mtip)
    output logic [1:0]  ipi_o         // Machine software interrupt (msip)
);

    // ----------------------------------------------------------------
    // Register interface typedef
    // addr = 16 bits (BlockAw=16), data = 32 bits, strb = 4 bits
    // Creates reg_req_t and reg_rsp_t
    // ----------------------------------------------------------------
    `REG_BUS_TYPEDEF_ALL(reg, logic [15:0], logic [31:0], logic [3:0])

    reg_req_t  reg_req;
    reg_rsp_t  reg_rsp;

    // ----------------------------------------------------------------
    // Pack APB signals into reg_req
    // CLINT uses lower 16 bits of address (BlockAw=16)
    // valid asserted only in APB ACCESS phase (psel & penable)
    // ----------------------------------------------------------------
    always_comb begin
        reg_req.addr  = paddr_i[15:0];
        reg_req.write = pwrite_i;
        reg_req.wdata = pwdata_i;
        reg_req.wstrb = 4'hF;
        reg_req.valid = psel_i & penable_i;
    end

    // ----------------------------------------------------------------
    // Unpack reg_rsp to APB
    // PREADY = register bank ready (single-cycle response for reg banks)
    // Only assert PREADY/PSLVERR during ACCESS phase
    // ----------------------------------------------------------------
    assign prdata_o  = reg_rsp.rdata;
    assign pready_o  = (psel_i & penable_i) ? reg_rsp.ready : 1'b0;
    assign pslverr_o = (psel_i & penable_i) ? reg_rsp.error : 1'b0;

    // ----------------------------------------------------------------
    // CLINT instantiation
    // ----------------------------------------------------------------
    clint #(
        .reg_req_t (reg_req_t),
        .reg_rsp_t (reg_rsp_t)
    ) i_clint (
        .clk_i,
        .rst_ni,
        .testmode_i,
        .reg_req_i   (reg_req),
        .reg_rsp_o   (reg_rsp),
        .rtc_i,
        .timer_irq_o,
        .ipi_o
    );

endmodule
