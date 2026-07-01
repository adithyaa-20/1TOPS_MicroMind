// =====================================================================
// core_memory_subsystem.sv
//
// Purpose:
//   Wrapper for the SoC internal subsystem:
//   RISC-V core <-> AXI-Lite interconnect <-> {Boot ROM,
//   Instruction SRAM, Data SRAM, AXI-to-APB bridge}
//
// Status:
//   - axi_lite_xbar        : instantiated and connected
//   - APB bridge port      : exposed to soc_top via apb_bridge_req/resp
//   - Core ports           : declared but commented out (step 4)
//   - Boot ROM / SRAMs     : tied off (step 4)
//
// Dependencies:
//   - core_memory_pkg.sv   (struct types, Cfg, address map)
//   - axi/typedef.svh      (via core_memory_pkg.sv)
//   - axi_lite_xbar.sv     (pulp-platform/axi)
// =====================================================================

module core_memory_subsystem
  import core_memory_pkg::*;
(
  input  logic clk_i,
  input  logic rst_ni,
  input  logic test_i,

  // ── TODO (step 4): RISC-V core instruction bus ──────────────────
  // Uncomment when core RTL is ready
  // input  axi_lite_req_t   instr_req_i,
  // output axi_lite_resp_t  instr_resp_o,

  // ── TODO (step 4): RISC-V core data bus ─────────────────────────
  // Uncomment when core RTL is ready
  // input  axi_lite_req_t   data_req_i,
  // output axi_lite_resp_t  data_resp_o,

  // ── APB bridge AXI-Lite master port ─────────────────────────────
  // Exposed to soc_top so it can connect to peripheral_subsystem
  // via axi_lite_to_apb bridge
  output axi_lite_req_t   apb_bridge_req_o,
  input  axi_lite_resp_t  apb_bridge_resp_i
);

  // -----------------------------------------------------------------
  // Xbar-side signal arrays
  //
  //   slv_ports_*  -- xbar "slave ports" = where MASTERS attach
  //                   [MST_IDX_INSTR_BUS] = core instruction bus
  //                   [MST_IDX_DATA_BUS]  = core data bus
  //
  //   mst_ports_*  -- xbar "master ports" = where SLAVES attach
  //                   [SLV_IDX_BOOTROM]    = Boot ROM
  //                   [SLV_IDX_INSTR_SRAM] = Instruction SRAM
  //                   [SLV_IDX_DATA_SRAM]  = Data SRAM
  //                   [SLV_IDX_APB_BRIDGE] = AXI-to-APB bridge
  //
  //   Names are from the xbar's own point of view, not the core's.
  // -----------------------------------------------------------------
  axi_lite_req_t  [NUM_MASTERS-1:0] slv_ports_req;
  axi_lite_resp_t [NUM_MASTERS-1:0] slv_ports_resp;

  axi_lite_req_t  [NUM_SLAVES-1:0]  mst_ports_req;
  axi_lite_resp_t [NUM_SLAVES-1:0]  mst_ports_resp;

  // -----------------------------------------------------------------
  // Master port tie-offs
  //
  // Core buses: tied to all-zero until step 4
  // (no valid asserted -> xbar sees no transactions)
  // -----------------------------------------------------------------
  assign slv_ports_req[MST_IDX_INSTR_BUS] = '0;  // TODO (step 4): replace with instr_req_i
  assign slv_ports_req[MST_IDX_DATA_BUS]  = '0;  // TODO (step 4): replace with data_req_i

  // -----------------------------------------------------------------
  // Slave port connections
  //
  // APB bridge: connected to top-level ports
  // Boot ROM / SRAMs: tied off until step 4
  // -----------------------------------------------------------------
  assign apb_bridge_req_o                        = mst_ports_req[SLV_IDX_APB_BRIDGE];
  assign mst_ports_resp[SLV_IDX_APB_BRIDGE]      = apb_bridge_resp_i;

  assign mst_ports_resp[SLV_IDX_BOOTROM]         = '0; // TODO (step 4): connect Boot ROM
  assign mst_ports_resp[SLV_IDX_INSTR_SRAM]      = '0; // TODO (step 4): connect Instr SRAM
  assign mst_ports_resp[SLV_IDX_DATA_SRAM]       = '0; // TODO (step 4): connect Data SRAM

  // -----------------------------------------------------------------
  // Default master port config
  //
  // No default master port enabled — unmapped addresses return
  // DECERR from the xbar's internal decode-error slave.
  //
  // MST_IDX_WIDTH uses the safe formula:
  //   (N > 1) ? $clog2(N) : 1
  // to avoid a zero-width vector when N=1.
  // -----------------------------------------------------------------
  localparam int unsigned MST_IDX_WIDTH =
      (NUM_SLAVES > 1) ? $clog2(NUM_SLAVES) : 1;

  logic [NUM_MASTERS-1:0]                     en_default_mst_port;
  logic [NUM_MASTERS-1:0][MST_IDX_WIDTH-1:0]  default_mst_port;

  assign en_default_mst_port = '0;
  assign default_mst_port    = '0;

  // -----------------------------------------------------------------
  // axi_lite_xbar instantiation
  // -----------------------------------------------------------------
  axi_lite_xbar #(
    .Cfg        ( CoreMemXbarCfg            ),
    .aw_chan_t  ( axi_lite_aw_chan_t        ),
    .w_chan_t   ( axi_lite_w_chan_t         ),
    .b_chan_t   ( axi_lite_b_chan_t         ),
    .ar_chan_t  ( axi_lite_ar_chan_t        ),
    .r_chan_t   ( axi_lite_r_chan_t         ),
    .axi_req_t  ( axi_lite_req_t           ),
    .axi_resp_t ( axi_lite_resp_t          ),
    .rule_t     ( axi_pkg::xbar_rule_32_t  )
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
