// core_memory_pkg.sv
//
// Purpose:
//   Defines the AXI4-Lite request/response struct types used on the
//   core <-> AXI-Lite interconnect <-> {Boot ROM, Data SRAM, Instr SRAM, APB bridge}
//   side of M_Square-SoC (the "SoC Internal" top circle in the block diagram).
//
//   Depends on the AXI_LITE_TYPEDEF_* macros from pulp-platform/axi's
//   include/axi/typedef.svh. Make sure that file is on the include path
//   (add `axi` as a Bender dependency, same way `apb` was added).
//
// Verified against upstream source (pulp-platform/axi, include/axi/typedef.svh):
//   - AXI-Lite channels carry NO id/user fields (unlike full AXI4) -- this is
//     a real, separate macro family (AXI_LITE_TYPEDEF_*), not the AXI4 macros
//     called with dummy id/user widths.
//   - `AXI_LITE_TYPEDEF_ALL(__name, addr_t, data_t, strb_t) generates everything
//     in one shot: __name_aw_chan_t, __name_w_chan_t, __name_b_chan_t,
//     __name_ar_chan_t, __name_r_chan_t, __name_req_t, __name_resp_t.
//     Using this single macro instead of 7 separate calls to reduce typo risk.

`include "axi/typedef.svh"
// NOTE: BOOTROM_*/INSTR_SRAM_*/DATA_SRAM_*/AXI_APB_BRIDGE_* address defines
// used below are expected to live in your existing soc_defines.vh, merged
// in alongside PLIC_START_ADDR/PLIC_END_ADDR (see soc_defines_merge_snippet.vh
// for the exact block to paste in). If core_memory_pkg.sv is compiled in a
// context where soc_defines.vh is not already `included elsewhere in your
// filelist ahead of this file, add that `include here explicitly:
`include "soc_defines.vh"

package core_memory_pkg;

  // ---------------------------------------------------------------------
  // Widths
  // ---------------------------------------------------------------------
  localparam int unsigned AXI_LITE_ADDR_WIDTH = 32;
  localparam int unsigned AXI_LITE_DATA_WIDTH = 32;
  localparam int unsigned AXI_LITE_STRB_WIDTH = AXI_LITE_DATA_WIDTH / 8;

  // ---------------------------------------------------------------------
  // Base types
  // ---------------------------------------------------------------------
  typedef logic [AXI_LITE_ADDR_WIDTH-1:0] axi_lite_addr_t;
  typedef logic [AXI_LITE_DATA_WIDTH-1:0] axi_lite_data_t;
  typedef logic [AXI_LITE_STRB_WIDTH-1:0] axi_lite_strb_t;

  // ---------------------------------------------------------------------
  // Channel + Request/Response structs, generated in one shot.
  //
  // Expands to (verified macro body from upstream typedef.svh):
  //   axi_lite_aw_chan_t   { addr_t addr; axi_pkg::prot_t prot; }
  //   axi_lite_w_chan_t    { data_t data; strb_t strb; }
  //   axi_lite_b_chan_t    { axi_pkg::resp_t resp; }
  //   axi_lite_ar_chan_t   { addr_t addr; axi_pkg::prot_t prot; }
  //   axi_lite_r_chan_t    { data_t data; axi_pkg::resp_t resp; }
  //   axi_lite_req_t       { aw, aw_valid, w, w_valid, b_ready, ar, ar_valid, r_ready }
  //   axi_lite_resp_t      { aw_ready, w_ready, b, b_valid, ar_ready, r, r_valid }
  // ---------------------------------------------------------------------
  `AXI_LITE_TYPEDEF_ALL(axi_lite, axi_lite_addr_t, axi_lite_data_t, axi_lite_strb_t)

  // ---------------------------------------------------------------------
  // Xbar port counts (see crossbar naming note below)
  //
  //   NoSlvPorts = number of MASTERS attaching to the xbar
  //              = core instruction bus + core data bus = 2
  //   NoMstPorts = number of SLAVES attaching to the xbar
  //              = Boot ROM + Data SRAM + Instruction SRAM + APB bridge = 4
  //
  //   Reminder: xbar port names are from the xbar's own point of view,
  //   not from the core's point of view. Do not flip these.
  // ---------------------------------------------------------------------
  localparam int unsigned NUM_MASTERS = 2;  // instr bus, data bus
  localparam int unsigned NUM_SLAVES  = 4;  // boot rom, data sram, instr sram, apb bridge

  // Slave index assignment (xbar "master port" indices) -- placeholder,
  // confirm final order against soc_pkg.sv address map.
  // (Declared here in the same order as the address map table below,
  // for easy visual cross-check.)
  localparam int unsigned SLV_IDX_BOOTROM    = 0;
  localparam int unsigned SLV_IDX_INSTR_SRAM = 1;
  localparam int unsigned SLV_IDX_DATA_SRAM  = 2;
  localparam int unsigned SLV_IDX_APB_BRIDGE = 3;

  // Master (xbar "slave port") index assignment
  localparam int unsigned MST_IDX_INSTR_BUS = 0;
  localparam int unsigned MST_IDX_DATA_BUS  = 1;

  // ---------------------------------------------------------------------
  // Address map rule type + rule table for axi_lite_xbar's addr_map_i.
  //
  // Uses axi_pkg::xbar_rule_32_t (32-bit address variant), matching
  // AXI_LITE_ADDR_WIDTH = 32 above.
  //
  // NoAddrRules = 4 (Boot ROM, Instruction SRAM, Data SRAM, AXI-APB Bridge).
  // Debug Module range (0x0000_1000-0x0000_1FFF, see
  // soc_pkg_core_memory_additions.sv) is intentionally NOT in this table --
  // reserved only, not wired to a port. Any access into that range or any
  // other unmapped gap correctly falls through to the xbar's internal
  // decode-error slave (returns DECERR), which is the desired behavior.
  // ---------------------------------------------------------------------
  localparam int unsigned NUM_ADDR_RULES = 4;

  localparam axi_pkg::xbar_rule_32_t [NUM_ADDR_RULES-1:0] core_mem_addr_map = '{
    // idx: { idx, start_addr, end_addr }  -- field order per axi_pkg::xbar_rule_32_t
    '{idx: SLV_IDX_BOOTROM,    start_addr: `BOOTROM_START_ADDR,        end_addr: `BOOTROM_END_ADDR        + 1},
    '{idx: SLV_IDX_INSTR_SRAM, start_addr: `INSTR_SRAM_START_ADDR,     end_addr: `INSTR_SRAM_END_ADDR     + 1},
    '{idx: SLV_IDX_DATA_SRAM,  start_addr: `DATA_SRAM_START_ADDR,      end_addr: `DATA_SRAM_END_ADDR      + 1},
    '{idx: SLV_IDX_APB_BRIDGE, start_addr: `AXI_APB_BRIDGE_START_ADDR, end_addr: `AXI_APB_BRIDGE_END_ADDR + 1}
  };

  // ---------------------------------------------------------------------
  // axi_lite_xbar configuration struct (axi_pkg::xbar_cfg_t).
  //
  // Field list and order VERIFIED against this repo's vendored
  // rtl/bus/axi_pkg.sv::xbar_cfg_t (12 fields total):
  //
  //   NoSlvPorts, NoMstPorts, MaxMstTrans, MaxSlvTrans, FallThrough,
  //   LatencyMode, AxiIdWidthSlvPorts, AxiIdUsedSlvPorts,
  //   UniqueIds, AxiAddrWidth, AxiDataWidth, NoAddrRules
  //
  // NOTE (fixed 2026-09-05): a prior version of this file listed a
  // 13-field struct including PipelineStages, likely written against
  // a different/newer axi_pkg release. PipelineStages is not a member
  // of xbar_cfg_t in this repo's vendored axi_pkg.sv (see line 395) and
  // caused a VCS elaboration failure, cascading into 9 "cannot find
  // cell" errors downstream. Latency here is fully governed by
  // LatencyMode (CUT_ALL_AX); this axi_pkg version has no separate
  // pipeline-depth field.
  // AxiIdWidthSlvPorts / AxiIdUsedSlvPorts / UniqueIds: not used by the
  // AXI-Lite crossbar (no ID field exists in AXI-Lite) -- set to 0 per
  // upstream axi_lite_xbar.md guidance ("Not used... set default: '0").
  // ---------------------------------------------------------------------
  localparam axi_pkg::xbar_cfg_t CoreMemXbarCfg = '{
    NoSlvPorts:         NUM_MASTERS,        // 2: instr bus, data bus
    NoMstPorts:         NUM_SLAVES,         // 4: boot rom, instr sram, data sram, apb bridge
    MaxMstTrans:        1,                  // start at 1 in-flight per port (matches single-
    MaxSlvTrans:        1,                  // transaction-in-flight constraint already known
                                             // from the AXI-Lite-to-APB bridge FSM)
    FallThrough:        1'b0,               // recommended default
    LatencyMode:        axi_pkg::CUT_ALL_AX,// recommended default (2-cycle latency on AW/AR)
    AxiIdWidthSlvPorts: 0,                  // unused by AXI-Lite
    AxiIdUsedSlvPorts:  0,                  // unused by AXI-Lite
    UniqueIds:          1'b0,               // unused by AXI-Lite
    AxiAddrWidth:       AXI_LITE_ADDR_WIDTH,
    AxiDataWidth:       AXI_LITE_DATA_WIDTH,
    NoAddrRules:        NUM_ADDR_RULES
  };

endpackage
