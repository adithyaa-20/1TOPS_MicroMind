`include "apb/typedef.svh"

module gpio_apb_flat #(
    parameter int unsigned ADDR_WIDTH = 32,
    parameter int unsigned DATA_WIDTH = 32
)(
    input  logic                    clk_i,
    input  logic                    rst_ni,
    input  logic [ADDR_WIDTH-1:0]   paddr_i,
    input  logic [DATA_WIDTH-1:0]   pwdata_i,
    input  logic                    pwrite_i,
    input  logic                    psel_i,
    input  logic                    penable_i,
    output logic [DATA_WIDTH-1:0]   prdata_o,
    output logic                    pready_o,
    output logic                    pslverr_o,
    input  logic [31:0]             gpio_in_i,
    output logic [31:0]             gpio_out_o,
    output logic [31:0]             gpio_tx_en_o,
    output logic [31:0]             gpio_in_sync_o,
    output logic                    global_irq_o,
    output logic [31:0]             pin_irq_o
);

    `APB_TYPEDEF_ALL(apb, logic [ADDR_WIDTH-1:0], logic [DATA_WIDTH-1:0],
                     logic [DATA_WIDTH/8-1:0])

    apb_req_t  apb_req;
    apb_resp_t apb_rsp;

    assign apb_req.paddr   = paddr_i;
    assign apb_req.pwdata  = pwdata_i;
    assign apb_req.pwrite  = pwrite_i;
    assign apb_req.psel    = psel_i;
    assign apb_req.penable = penable_i;
    assign apb_req.pstrb   = '1;
    assign apb_req.pprot   = '0;

    assign prdata_o  = apb_rsp.prdata;
    assign pready_o  = apb_rsp.pready;
    assign pslverr_o = apb_rsp.pslverr;

    gpio_apb_wrap #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH),
        .apb_req_t  (apb_req_t),
        .apb_rsp_t  (apb_resp_t)
    ) i_gpio_apb_wrap (
        .clk_i,
        .rst_ni,
        .gpio_in                (gpio_in_i),
        .gpio_out               (gpio_out_o),
        .gpio_tx_en_o           (gpio_tx_en_o),
        .gpio_in_sync_o         (gpio_in_sync_o),
        .global_interrupt_o     (global_irq_o),
        .pin_level_interrupts_o (pin_irq_o),
        .apb_req_i              (apb_req),
        .apb_rsp_o              (apb_rsp)
    );

endmodule
