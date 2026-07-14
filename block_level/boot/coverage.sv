
module boot_rom_coverage_bind #(
    parameter ADDR_WIDTH = 10
)(
    input wire clk,
    input wire rst_n,

    // Read address channel (bus-level, for context)
    input wire        s_axi_arvalid,
    input wire        s_axi_arready,
    input wire        s_axi_rvalid,
    input wire        s_axi_rready,
    input wire [1:0]  s_axi_rresp,
    input wire        s_axi_bvalid,
    input wire        s_axi_bready,
    input wire [1:0]  s_axi_bresp,
    input wire        s_axi_awvalid,
    input wire        s_axi_awready,
    input wire        s_axi_wvalid,
    input wire        s_axi_wready,

    // Internal DUT state (bound directly, not exposed as ports on boot_rom)
    input wire                     ar_seen,
    input wire                     rd_pending,
    input wire [ADDR_WIDTH-1:0]    rd_addr_lat,
    input wire [ADDR_WIDTH-1:0]    rd_addr_pend,
    input wire                     rd_oob_lat,
    input wire                     rd_oob_pend,
    input wire                     aw_done,
    input wire                     w_done
);

    covergroup cg_ar_seen_glitch @(posedge clk iff rst_n);
        cp_ar_seen_state: coverpoint ar_seen {
            bins idle_or_new_req = {1'b0};
            bins already_accepted = {1'b1};
        }
        cp_lingering_arvalid: coverpoint (s_axi_arvalid && ar_seen && !s_axi_arready) {
            bins no_lingering  = {1'b0};
            bins lingering_ok  = {1'b1}; // ARVALID held past accept, correctly suppressed
        }
        cx_seen_x_lingering: cross cp_ar_seen_state, cp_lingering_arvalid;
    endgroup

    covergroup cg_pipeline_occupancy @(posedge clk iff rst_n);
        cp_slot_state: coverpoint {s_axi_rvalid, rd_pending} {
            bins empty            = {2'b00}; // no active, no pending
            bins active_only      = {2'b10}; // active slot busy, pending free
            bins active_and_pend  = {2'b11}; // both slots occupied (full pipe)
            illegal_bins bad      = {2'b01}; // pending set without active — should never occur
        }
    endgroup

    covergroup cg_oob_latch @(posedge clk iff rst_n);
        cp_oob_lat:  coverpoint rd_oob_lat  { bins in_range = {1'b0}; bins oob = {1'b1}; }
        cp_oob_pend: coverpoint rd_oob_pend { bins in_range = {1'b0}; bins oob = {1'b1}; }
        cx_lat_x_pend: cross cp_oob_lat, cp_oob_pend;
    endgroup

    
    covergroup cg_write_fsm @(posedge clk iff rst_n);
        cp_aw_w_state: coverpoint {aw_done, w_done} {
            bins neither    = {2'b00};
            bins aw_only    = {2'b10}; // AW accepted, waiting on W
            bins w_only     = {2'b01}; // W accepted, waiting on AW
            bins both       = {2'b11}; // both accepted, response can fire
        }
    endgroup

    
    covergroup cg_bresp_slverr_only @(posedge clk iff (rst_n && s_axi_bvalid));
        cp_bresp: coverpoint s_axi_bresp {
            bins slverr_expected = {2'b10};
            illegal_bins wrong   = default; // any other value is a real DUT bug
        }
    endgroup

    cg_ar_seen_glitch      cg_ar_seen_glitch_i      = new();
    cg_pipeline_occupancy  cg_pipeline_occupancy_i  = new();
    cg_oob_latch           cg_oob_latch_i           = new();
    cg_write_fsm           cg_write_fsm_i           = new();
    cg_bresp_slverr_only   cg_bresp_slverr_only_i   = new();

endmodule : boot_rom_coverage_bind


bind boot_rom boot_rom_coverage_bind #(
    .ADDR_WIDTH(ADDR_WIDTH)
) u_boot_rom_cov_bind (
    .clk            (clk),
    .rst_n          (rst_n),
    .s_axi_arvalid  (s_axi_arvalid),
    .s_axi_arready  (s_axi_arready),
    .s_axi_rvalid   (s_axi_rvalid),
    .s_axi_rready   (s_axi_rready),
    .s_axi_rresp    (s_axi_rresp),
    .s_axi_bvalid   (s_axi_bvalid),
    .s_axi_bready   (s_axi_bready),
    .s_axi_bresp    (s_axi_bresp),
    .s_axi_awvalid  (s_axi_awvalid),
    .s_axi_awready  (s_axi_awready),
    .s_axi_wvalid   (s_axi_wvalid),
    .s_axi_wready   (s_axi_wready),
    .ar_seen        (ar_seen),
    .rd_pending     (rd_pending),
    .rd_addr_lat    (rd_addr_lat),
    .rd_addr_pend   (rd_addr_pend),
    .rd_oob_lat     (rd_oob_lat),
    .rd_oob_pend    (rd_oob_pend),
    .aw_done        (aw_done),
    .w_done         (w_done)
);

