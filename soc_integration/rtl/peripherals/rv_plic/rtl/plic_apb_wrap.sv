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
//
// FIX: paddr_i is a full 32-bit APB address but only paddr_i[5:0] ever
// maps to a real register (BlockAw=6, per rv_plic_reg_pkg.sv). Any
// address with bits[31:6] set (e.g. 0x40, 0x44, 0x80, 0xc0, 0x208,
// 0xdead0000) used to silently alias onto whatever register its low
// 6 bits happened to match, instead of being rejected -- rv_plic_reg_top.sv's own addrmiss/wr_err logic
// never even saw the real address, so it never had a chance to flag the
// access as an error. This is the "STILL OPEN" item plic_ref_model.sv's
// header pointed at this file to diagnose (COR_01, addr=0xdead0000; also
// explains the addr=0x208 mismatches, which aliased onto real PRIO0).
// The earlier version only checked bits[31:8], so bits [7:6] still slipped
// through (0x40/0x80/0xc0 -> IP, 0x44 -> LE, seen from cov_unmapped_addr_test).
// Now any access with a nonzero upper address is rejected at this wrapper
// (pslverr_o=1, reg_req.valid gated off) before it ever reaches rv_plic.

`include "register_interface/typedef.svh"
`include "register_interface/assign.svh"

module plic_apb_wrap #(
    // FIX: was 32. rv_plic_reg_top.sv only implements 10 sources, so with
    // N_SOURCE=32 sources 10..31 of prio/ie/le were left undriven in the DUT.
    parameter int N_SOURCE = 10,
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
    // addr = BlockAw bits (6, per rv_plic_reg_pkg.sv), data = 32 bits,
    // strb = 4 bits. Creates reg_req_t and reg_rsp_t.
    // ----------------------------------------------------------------
    localparam int BLOCK_AW = rv_plic_reg_pkg::BlockAw;   // 6

    `REG_BUS_TYPEDEF_ALL(reg, logic [BLOCK_AW-1:0], logic [31:0], logic [3:0])

    reg_req_t  reg_req;
    reg_rsp_t  reg_rsp;

    // FIX: any address with bits[31:BLOCK_AW] set (i.e. [31:6]) does not map
    // to any real register -- reject it here instead of silently truncating
    // it onto whatever register paddr_i[BLOCK_AW-1:0] happens to match.
    logic addr_oob;
    assign addr_oob = |(paddr_i >> BLOCK_AW);

    // ----------------------------------------------------------------
    // Pack APB signals into reg_req
    // valid asserted only in APB ACCESS phase (psel & penable), and only
    // when the address is actually in range.
    // ----------------------------------------------------------------
    always_comb begin
        reg_req.addr  = paddr_i[BLOCK_AW-1:0];
        reg_req.write = pwrite_i;
        reg_req.wdata = pwdata_i;
        reg_req.wstrb = 4'hF;
        reg_req.valid = (psel_i & penable_i) & ~addr_oob;
    end

    // ----------------------------------------------------------------
    // Unpack reg_rsp to APB
    // PREADY = register bank ready (single-cycle response for reg banks)
    // Only assert PREADY/PSLVERR during ACCESS phase.
    // FIX: an out-of-range address now completes immediately with
    // pslverr_o=1 and prdata_o=0, rather than returning whatever
    // reg_rsp reported for the aliased in-range register.
    // ----------------------------------------------------------------
    assign prdata_o  = addr_oob ? 32'h0 : reg_rsp.rdata;
    assign pready_o  = (psel_i & penable_i) ? (addr_oob ? 1'b1 : reg_rsp.ready) : 1'b0;
    assign pslverr_o = (psel_i & penable_i) ? (addr_oob ? 1'b1 : reg_rsp.error) : 1'b0;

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
