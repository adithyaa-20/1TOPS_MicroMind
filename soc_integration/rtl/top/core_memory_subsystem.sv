// core_memory_subsystem.sv
//
// Purpose:
//   Wrapper for the "SoC Internal" top circle of M_Square-SoC's block
//   diagram: RISC-V core <-> AXI-Lite interconnect <-> {Boot ROM,
//   Data SRAM, Instruction SRAM, AXI-to-APB bridge}.
//
// Status (as of this revision):
//   - axi_lite_xbar: REAL IP, instantiated below.
//   - Core, Boot ROM, Data SRAM, Instruction SRAM, APB bridge: NOT YET
//     CONNECTED. Step 3 only wires up the xbar itself; ports for the
//     2 masters and 4 slaves are left dangling/tied off below with a
//     clear TODO marker. Stub modules for these come in step 4.
//
// Dependencies:
//   - core_memory_pkg.sv      (struct types, Cfg, address map)
//   - axi/typedef.svh          (via core_memory_pkg.sv)
//   - axi_lite_xbar.sv         (pulp-platform/axi, add as Bender dependency)

module core_memory_subsystem (
  input  logic clk_i,
  input  logic rst_ni,
  input  logic test_i

  // TODO (step 4): add core instr/data master ports here
  // TODO (step 4): add Boot ROM / Data SRAM / Instruction SRAM / APB
  //                bridge slave ports here
);

  import core_memory_pkg::*;

  // ---------------------------------------------------------------------
  // Xbar-side signal arrays.
  //
  //   slv_ports_*  -- xbar's "slave ports" = where MASTERS attach
  //                   index 0: core instruction bus (MST_IDX_INSTR_BUS)
  //                   index 1: core data bus        (MST_IDX_DATA_BUS)
  //
  //   mst_ports_*  -- xbar's "master ports" = where SLAVES attach
  //                   index 0: Boot ROM          (SLV_IDX_BOOTROM)
  //                   index 1: Instruction SRAM   (SLV_IDX_INSTR_SRAM)
  //                   index 2: Data SRAM          (SLV_IDX_DATA_SRAM)
  //                   index 3: AXI-to-APB bridge  (SLV_IDX_APB_BRIDGE)
  //
  //   Reminder: these names are from the xbar's own point of view, not
  //   the core's. See core_memory_pkg.sv header comment.
  // ---------------------------------------------------------------------
  axi_lite_req_t  [NUM_MASTERS-1:0] slv_ports_req;
  axi_lite_resp_t [NUM_MASTERS-1:0] slv_ports_resp;

  axi_lite_req_t  [NUM_SLAVES-1:0]  mst_ports_req;
  axi_lite_resp_t [NUM_SLAVES-1:0]  mst_ports_resp;

  // ---------------------------------------------------------------------
  // TEMPORARY tie-offs until step 4 stubs exist.
  //
  // Masters (slv_ports_req going INTO the xbar) tied to all-zero requests
  // (no valid asserted -> xbar sees no transactions).
  // Slaves (mst_ports_resp coming BACK from slaves INTO the xbar) tied to
  // all-zero responses (no ready asserted -> any real transaction would
  // stall, which is fine since nothing should be issuing transactions yet).
  //
  // REMOVE these tie-offs in step 4 once core_stub / bootrom_stub /
  // data_sram_stub / instr_sram_stub / apb_bridge_stub are instantiated
  // and wired to slv_ports_req/resp and mst_ports_req/resp respectively.
  // ---------------------------------------------------------------------
  assign slv_ports_req = '0;
  assign mst_ports_resp = '0;

  // ---------------------------------------------------------------------
  // Default master port / decode-error config.
  // No default master port enabled for any slave port -- unmapped
  // addresses (e.g. the reserved Debug Module range) correctly fall
  // through to the xbar's internal decode-error slave (DECERR response).
  //
  // default_mst_port_i width MUST match axi_lite_xbar's own dependent
  // parameter exactly (verified against source):
  //   MstIdxWidth = (Cfg.NoMstPorts > 1) ? $clog2(Cfg.NoMstPorts) : 1
  // (NOT simply $clog2(NUM_SLAVES) -- that formula breaks if NUM_SLAVES
  // is ever 1, since $clog2(1) = 0 would give a zero-width vector.)
  // ---------------------------------------------------------------------
  localparam int unsigned MST_IDX_WIDTH =
      (NUM_SLAVES > 1) ? $clog2(NUM_SLAVES) : 1;

  logic [NUM_MASTERS-1:0]                     en_default_mst_port;
  logic [NUM_MASTERS-1:0][MST_IDX_WIDTH-1:0]  default_mst_port;

  assign en_default_mst_port = '0;
  assign default_mst_port    = '0;

  // ---------------------------------------------------------------------
  // axi_lite_xbar instantiation
  // ---------------------------------------------------------------------
  axi_lite_xbar #(
    .Cfg        ( CoreMemXbarCfg        ),
    .aw_chan_t  ( axi_lite_aw_chan_t    ),
    .w_chan_t   ( axi_lite_w_chan_t     ),
    .b_chan_t   ( axi_lite_b_chan_t     ),
    .ar_chan_t  ( axi_lite_ar_chan_t    ),
    .r_chan_t   ( axi_lite_r_chan_t     ),
    .axi_req_t  ( axi_lite_req_t        ),
    .axi_resp_t ( axi_lite_resp_t       ),
    .rule_t     ( axi_pkg::xbar_rule_32_t )
  ) i_core_mem_xbar (
    .clk_i,
    .rst_ni,
    .test_i,
    .slv_ports_req_i        ( slv_ports_req        ),
    .slv_ports_resp_o       ( slv_ports_resp       ),
    .mst_ports_req_o        ( mst_ports_req        ),
    .mst_ports_resp_i       ( mst_ports_resp       ),
    .addr_map_i             ( core_mem_addr_map    ),
    .en_default_mst_port_i  ( en_default_mst_port  ),
    .default_mst_port_i     ( default_mst_port     )
  );

endmodule
