// =====================================================================
// core_memory_subsystem.sv
// No changes from verified version — already correct.
//
// Exposes apb_bridge_req_o / apb_bridge_resp_i so soc_top can
// connect directly to peripheral_subsystem.
// =====================================================================

module core_memory_subsystem
  import core_memory_pkg::*;
(
  input  logic clk_i,
  input  logic rst_ni,
  input  logic test_i,

  // ── TODO (step 4): RISC-V core instruction bus ──────────────────
  // input  axi_lite_req_t   instr_req_i,
  // output axi_lite_resp_t  instr_resp_o,

  // ── Verification-exposed data bus (RISC-V core TODO step 4 replaces this) ──
  input  axi_lite_req_t   data_req_i,
  output axi_lite_resp_t  data_resp_o,

  // ── APB bridge AXI-Lite master port — connects to peripheral_subsystem
  output axi_lite_req_t   apb_bridge_req_o,
  input  axi_lite_resp_t  apb_bridge_resp_i
);

  axi_lite_req_t  [NUM_MASTERS-1:0] slv_ports_req;
  axi_lite_resp_t [NUM_MASTERS-1:0] slv_ports_resp;

  axi_lite_req_t  [NUM_SLAVES-1:0]  mst_ports_req;
  axi_lite_resp_t [NUM_SLAVES-1:0]  mst_ports_resp;

  // Instruction bus tied off until step 4 (core not yet present)
  assign slv_ports_req[MST_IDX_INSTR_BUS] = '0;
  // Data bus exposed for verification / eventual core connection
  assign slv_ports_req[MST_IDX_DATA_BUS]  = data_req_i;
  assign data_resp_o                      = slv_ports_resp[MST_IDX_DATA_BUS];

  // APB bridge port exposed to soc_top
  assign apb_bridge_req_o                   = mst_ports_req[SLV_IDX_APB_BRIDGE];
  assign mst_ports_resp[SLV_IDX_APB_BRIDGE] = apb_bridge_resp_i;

  // SRAMs and Boot ROM tied off until step 4
  assign mst_ports_resp[SLV_IDX_BOOTROM]    = '0;
  assign mst_ports_resp[SLV_IDX_INSTR_SRAM] = '0;
  assign mst_ports_resp[SLV_IDX_DATA_SRAM]  = '0;

  localparam int unsigned MST_IDX_WIDTH =
      (NUM_SLAVES > 1) ? $clog2(NUM_SLAVES) : 1;

  logic [NUM_MASTERS-1:0]                    en_default_mst_port;
  logic [NUM_MASTERS-1:0][MST_IDX_WIDTH-1:0] default_mst_port;

  assign en_default_mst_port = '0;
  assign default_mst_port    = '0;

  axi_lite_xbar #(
    .Cfg        ( CoreMemXbarCfg           ),
    .aw_chan_t  ( axi_lite_aw_chan_t       ),
    .w_chan_t   ( axi_lite_w_chan_t        ),
    .b_chan_t   ( axi_lite_b_chan_t        ),
    .ar_chan_t  ( axi_lite_ar_chan_t       ),
    .r_chan_t   ( axi_lite_r_chan_t        ),
    .axi_req_t  ( axi_lite_req_t          ),
    .axi_resp_t ( axi_lite_resp_t         ),
    .rule_t     ( axi_pkg::xbar_rule_32_t )
  ) i_core_mem_xbar (
    .clk_i,
    .rst_ni,
    .test_i,
    .slv_ports_req_i       ( slv_ports_req       ),
    .slv_ports_resp_o      ( slv_ports_resp       ),
    .mst_ports_req_o       ( mst_ports_req        ),
    .mst_ports_resp_i      ( mst_ports_resp       ),
    .addr_map_i            ( core_mem_addr_map    ),
    .en_default_mst_port_i ( en_default_mst_port  ),
    .default_mst_port_i    ( default_mst_port     )
  );

endmodule

