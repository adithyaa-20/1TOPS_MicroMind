module boot_rom_assertions_bind #(
    parameter ADDR_WIDTH = 10
)(
    input wire clk,
    input wire rst_n,

    input wire        s_axi_arvalid,
    input wire        s_axi_arready,
    input wire        s_axi_rvalid,
    input wire        s_axi_rready,
    input wire [1:0]  s_axi_rresp,
    input wire        s_axi_awvalid,
    input wire        s_axi_awready,
    input wire        s_axi_wvalid,
    input wire        s_axi_wready,
    input wire        s_axi_bvalid,
    input wire        s_axi_bready,
    input wire [1:0]  s_axi_bresp,

    input wire                     ar_seen,
    input wire                     rd_pending,
    input wire [ADDR_WIDTH-1:0]    rd_addr_lat,
    input wire [ADDR_WIDTH-1:0]    rd_addr_pend,
    input wire                     rd_oob_lat,
    input wire                     rd_oob_pend,
    input wire                     aw_done,
    input wire                     w_done
);

    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);



    property p_arready_acks_arvalid;
        (s_axi_arvalid && !ar_seen && !(s_axi_rvalid && rd_pending)) |=> s_axi_arready;
    endproperty
    a_arready_acks_arvalid: assert property (p_arready_acks_arvalid)
        else $error("ARVALID pulse was not acknowledged by ARREADY one cycle later");

    property p_awready_acks_awvalid;
        (s_axi_awvalid && !aw_done && !s_axi_bvalid) |=> s_axi_awready;
    endproperty
    a_awready_acks_awvalid: assert property (p_awready_acks_awvalid)
        else $error("AWVALID pulse was not acknowledged by AWREADY one cycle later");

    property p_wready_acks_wvalid;
        (s_axi_wvalid && !w_done && !s_axi_bvalid) |=> s_axi_wready;
    endproperty
    a_wready_acks_wvalid: assert property (p_wready_acks_wvalid)
        else $error("WVALID pulse was not acknowledged by WREADY one cycle later");

    property p_rvalid_stable_until_ready;
        s_axi_rvalid && !s_axi_rready |=> s_axi_rvalid || $past(s_axi_rready);
    endproperty
    a_rvalid_stable_until_ready: assert property (p_rvalid_stable_until_ready)
        else $error("RVALID dropped before RREADY handshake completed");

    property p_bvalid_stable_until_ready;
        s_axi_bvalid && !s_axi_bready |=> s_axi_bvalid || $past(s_axi_bready);
    endproperty
    a_bvalid_stable_until_ready: assert property (p_bvalid_stable_until_ready)
        else $error("BVALID dropped before BREADY handshake completed");

    a_bresp_always_slverr: assert property (
        s_axi_bvalid |-> s_axi_bresp == 2'b10
    ) else $error("BRESP != SLVERR while BVALID high — ROM write incorrectly ack'd");

    a_no_x_rvalid: assert property (!$isunknown(s_axi_rvalid))
        else $error("s_axi_rvalid is X/Z");
    a_no_x_bvalid: assert property (!$isunknown(s_axi_bvalid))
        else $error("s_axi_bvalid is X/Z");


    a_no_orphan_pending: assert property (
        !(rd_pending && !s_axi_rvalid)
    ) else $error("rd_pending set with active slot idle — orphaned pending request");

    a_ar_seen_clears: assert property (
        !s_axi_arvalid |=> !ar_seen
    ) else $error("ar_seen failed to clear after ARVALID deasserted");

    a_aw_done_clears_with_bvalid: assert property (
        s_axi_bvalid |=> !aw_done || $past(s_axi_bvalid && s_axi_bready)
    ) else $error("aw_done did not clear as expected around BVALID");


    cover property (
        (s_axi_rvalid && !rd_pending) ##1
        (s_axi_rvalid && rd_pending)[->1] ##1
        (s_axi_rvalid && !rd_pending)[->1] ##1
        (!s_axi_rvalid)[->1]
    );

    cover property (
        s_axi_arvalid && s_axi_arready ##1 s_axi_arvalid && s_axi_arready
    );

    cover property (
        (s_axi_rvalid && s_axi_rready && !rd_pending) &&
        (s_axi_arvalid && s_axi_arready)
    );

    cover property (
        s_axi_rvalid && rd_pending && s_axi_arvalid && !s_axi_arready
    );

    cover property (rd_oob_lat && !rd_oob_pend && rd_pending);

    cover property (!rd_oob_lat && rd_oob_pend && rd_pending);

    cover property (rd_oob_lat && rd_oob_pend && rd_pending);

    cover property (
        (!aw_done && w_done) ##[1:$] (aw_done || (s_axi_awvalid && s_axi_awready))
    );

    cover property (
        (aw_done && !w_done) ##[1:$] (w_done || (s_axi_wvalid && s_axi_wready))
    );

    cover property (
        (s_axi_awvalid && s_axi_awready) && (s_axi_wvalid && s_axi_wready)
    );

    cover property (
        s_axi_bvalid && !s_axi_bready [*3:$] ##1 s_axi_bvalid && s_axi_bready
    );

    cover property (
        s_axi_rvalid && !s_axi_rready [*3:$] ##1 s_axi_rvalid && s_axi_rready
    );

endmodule : boot_rom_assertions_bind


bind boot_rom boot_rom_assertions_bind #(
    .ADDR_WIDTH(ADDR_WIDTH)
) u_boot_rom_assertions_bind (
    .clk            (clk),
    .rst_n          (rst_n),
    .s_axi_arvalid  (s_axi_arvalid),
    .s_axi_arready  (s_axi_arready),
    .s_axi_rvalid   (s_axi_rvalid),
    .s_axi_rready   (s_axi_rready),
    .s_axi_rresp    (s_axi_rresp),
    .s_axi_awvalid  (s_axi_awvalid),
    .s_axi_awready  (s_axi_awready),
    .s_axi_wvalid   (s_axi_wvalid),
    .s_axi_wready   (s_axi_wready),
    .s_axi_bvalid   (s_axi_bvalid),
    .s_axi_bready   (s_axi_bready),
    .s_axi_bresp    (s_axi_bresp),
    .ar_seen        (ar_seen),
    .rd_pending     (rd_pending),
    .rd_addr_lat    (rd_addr_lat),
    .rd_addr_pend   (rd_addr_pend),
    .rd_oob_lat     (rd_oob_lat),
    .rd_oob_pend    (rd_oob_pend),
    .aw_done        (aw_done),
    .w_done         (w_done)
);
