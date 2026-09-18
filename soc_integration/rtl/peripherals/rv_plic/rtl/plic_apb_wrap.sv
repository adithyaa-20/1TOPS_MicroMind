// plic_apb_wrap.sv
// APB wrapper for rv_plic (RISC-V Platform-Level Interrupt Controller)
// Translates APB to register_interface (reg_req_t/reg_rsp_t)
//
// Converted from a hand-written APB-to-TileLink-UL state machine to the
// plain register_interface (reg_iface) bus, matching rv_plic_reg.hjson's
// bus_interfaces protocol and the pattern already used by clint_apb_wrap.sv
// and gpio_apb_wrap.sv. TL-UL was never actually required by this SoC and
// pulled in a dependency chain (tlul_cmd_intg_chk, tlul_rsp_intg_gen,
// tlul_adapter_reg, prim_secded_pkg) that was never vendored into this repo.

`include "register_interface/typedef.svh"
`include "register_interface/assign.svh"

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

    // ----------------------------------------------------------------
    // Register interface typedef
    // addr = 6 bits (BlockAw=6, per rv_plic_reg_pkg.sv), data = 32 bits,
    // strb = 4 bits. Creates reg_req_t and reg_rsp_t.
    // ----------------------------------------------------------------
    `REG_BUS_TYPEDEF_ALL(reg, logic [7:0], logic [31:0], logic [3:0])

    reg_req_t  reg_req;
    reg_rsp_t  reg_rsp;

    // ----------------------------------------------------------------
    // Pack APB signals into reg_req
    // valid asserted only in APB ACCESS phase (psel & penable)
    // ----------------------------------------------------------------
    always_comb begin
        reg_req.addr  = paddr_i[7:0];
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
    // rv_plic instantiation
    // irq_o and irq_id_o are SV unpacked arrays — handle via intermediate
    // ----------------------------------------------------------------
    localparam int SRCW = $clog2(N_SOURCE + 1);

    logic            irq_int    [N_TARGET];
    logic [SRCW-1:0] irq_id_int [N_TARGET];

    assign irq_o    = irq_int[0];
    assign irq_id_o = irq_id_int[0];

    rv_plic #(
        .reg_req_t (reg_req_t),
        .reg_rsp_t (reg_rsp_t),
        .N_SOURCE  (N_SOURCE),
        .N_TARGET  (N_TARGET),
        .MAX_PRIO  (MAX_PRIO)
    ) i_rv_plic (
        .clk_i,
        .rst_ni,
        .reg_req_i  (reg_req),
        .reg_rsp_o  (reg_rsp),
        .intr_src_i (intr_src_i),
        .irq_o      (irq_int),
        .irq_id_o   (irq_id_int)
    );

endmodule
