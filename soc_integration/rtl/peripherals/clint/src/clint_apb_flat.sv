module clint_apb_flat (
    input  logic        clk_i, rst_ni,
    // flat APB in
    input  logic [31:0] paddr_i,
    ...
    output logic [31:0] prdata_o,
    output logic        pready_o,
    output logic        pslverr_o,
    // CLINT interrupt outputs
    output logic        mtime_irq_o,
    output logic        msip_irq_o
);
    reg_req_t req;
    reg_rsp_t rsp;

    // pack
    assign req.addr  = paddr_i;
    assign req.wdata = pwdata_i;
    assign req.write = pwrite_i;
    assign req.valid = psel_i & penable_i;
    assign req.wstrb = 4'hF;

    // unpack
    assign prdata_o  = rsp.rdata;
    assign pready_o  = rsp.ready;
    assign pslverr_o = rsp.error;

    clint #(...) clint_i (.clk_i, .rst_ni, .reg_req_i(req), .reg_rsp_o(rsp), ...);
endmodule
