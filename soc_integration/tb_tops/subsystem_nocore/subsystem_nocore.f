/home/tops/1TOPS_MicroMind/soc_integration/tb/global_timescale.sv
// ============================================================
// Filelist: subsystem_nocore.f
// AVIP base layer order copied from proven working Makefile:
//   axi4Lite_avip/sim/synopsysSim/makefile (VCS_CMD_RAND target)
// ============================================================

// ── DUT-side includes ────────────────────────────────────────────
+incdir+/home/tops/soc/.bender/git/checkouts/axi-26b654df6b6837b6/include
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include
+incdir+/home/tops/1TOPS_MicroMind/obi/include

// ── AXI base package — type/struct defs only ──────────────────────
/home/tops/soc/.bender/git/checkouts/axi-26b654df6b6837b6/src/axi_pkg.sv

// ── DUT-side packages ───────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/soc_defines.vh
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/core_memory_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/subsystem_addr_map_pkg.sv

// ── DUT RTL — canonical no-core source, NOT rtl/top/ ────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_demux.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_mux.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_err_slv.sv

/home/tops/soc/.bender/git/checkouts/axi-26b654df6b6837b6/src/axi_lite_to_axi.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_xbar.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/core_memory_subsystem.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_pkg.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/top_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/prim/rtl/prim_secded_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/prim/rtl/prim_secded_64_57_dec.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/prim/rtl/prim_secded_64_57_enc.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/tlul/rtl/tlul_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_reg_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_to_apb.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/tc_clk_gating.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_apb_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/apb_spi_master.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/apb_i2c.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/timer.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/apb_timer.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/plic_apb_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/peripheral_subsystem.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/tc_clk_mux2_shim.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/rstgen.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/rstgen_bypass.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/rst_sync.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/soc_top.sv

// ── AXI4-Lite AVIP base layer (order matches proven makefile) ────
-f $AXI4LITE_PROJECT/src/axi4LiteMasterVIP/src/axi4LiteMasterWriteVIP/sim/Axi4LiteWriteMaster.f
-f $AXI4LITE_PROJECT/src/axi4LiteMasterVIP/src/axi4LiteMasterReadVIP/sim/Axi4LiteReadMaster.f
-f $AXI4LITE_PROJECT/src/axi4LiteSlaveVIP/src/axi4LiteSlaveWriteVIP/sim/Axi4LiteWriteSlave.f
-f $AXI4LITE_PROJECT/src/axi4LiteSlaveVIP/src/axi4LiteSlaveReadVIP/sim/Axi4LiteReadSlave.f

// ── AXI4-Lite AVIP Env layer (Master + Slave env packages) ───────
+incdir+$AXI4LITE_MASTER/src/axi4LiteMasterEnv/
+incdir+$AXI4LITE_MASTER/src/axi4LiteMasterEnv/masterVirtualSequencer/
+incdir+$AXI4LITE_SLAVE/src/axi4LiteSlaveEnv/
+incdir+$AXI4LITE_SLAVE/src/axi4LiteSlaveEnv/slaveVirtualSequencer/
+incdir+$AXI4LITE_MASTER/src/axi4LiteMasterWriteVIP/src/masterWriteEnv/
+incdir+$AXI4LITE_MASTER/src/axi4LiteMasterReadVIP/src/masterReadEnv/
+incdir+$AXI4LITE_SLAVE/src/axi4LiteSlaveWriteVIP/src/slaveWriteEnv/
+incdir+$AXI4LITE_SLAVE/src/axi4LiteSlaveReadVIP/src/slaveReadEnv/
${AXI4LITE_MASTER}/src/axi4LiteMasterEnv/masterVirtualSequencer/Axi4LiteMasterVirtualSeqrPkg.sv
${AXI4LITE_SLAVE}/src/axi4LiteSlaveEnv/slaveVirtualSequencer/Axi4LiteSlaveVirtualSeqrPkg.sv
${AXI4LITE_MASTER}/src/axi4LiteMasterWriteVIP/src/masterWriteEnv/Axi4LiteWriteMasterEnvPkg.sv
${AXI4LITE_MASTER}/src/axi4LiteMasterReadVIP/src/masterReadEnv/Axi4LiteReadMasterEnvPkg.sv
${AXI4LITE_MASTER}/src/axi4LiteMasterEnv/Axi4LiteMasterEnvPkg.sv
${AXI4LITE_SLAVE}/src/axi4LiteSlaveWriteVIP/src/slaveWriteEnv/Axi4LiteWriteSlaveEnvPkg.sv
${AXI4LITE_SLAVE}/src/axi4LiteSlaveReadVIP/src/slaveReadEnv/Axi4LiteReadSlaveEnvPkg.sv
${AXI4LITE_SLAVE}/src/axi4LiteSlaveEnv/Axi4LiteSlaveEnvPkg.sv
${AXI4LITE_MASTER}/src/tb/Axi4LiteMasterInterface.sv
${AXI4LITE_MASTER}/src/axi4LiteMasterEnv/Axi4LiteMasterAgentBFM.sv
${AXI4LITE_SLAVE}/src/tb/Axi4LiteSlaveInterface.sv
${AXI4LITE_SLAVE}/src/axi4LiteSlaveEnv/Axi4LiteSlaveAgentBFM.sv

/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemAssertions.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemBridgeAssertions.sv

// ── Verification env / test packages (this project) ─────────────
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/env/
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/env/virtualSequencer/
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/virtualSequences/
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/test/
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/

/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/memmap_decode_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/pin_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/irq_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/env/MasterVIPSlaveIPEnvPkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/virtualSequences/SubsystemVirtualSeqPkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/virtualSequences/MasterVIPSlaveIPVirtualSeqPkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/test/MasterVIPSlaveIPTestPkg.sv

// ── HDL top + HVL top ─────────────────────────────────────────────
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/virtualSequences/

/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemHdlTop.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemHvlTop.sv
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/
+incdir+/home/tops/soc/.bender/git/checkouts/register_interface-90afff2a3c97c062/include/
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/rr_arb_tree.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/cf_math_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/addr_decode.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/addr_decode_dync.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/lzc.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/spill_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/spill_register_flushable.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fall_through_register.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fifo_v3.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/delta_counter.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/counter.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/onehot_to_bin.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/sync.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/shift_reg.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/popcount.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/apb_to_reg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/prim_subreg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/prim_subreg_ext.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_input_stage.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_apb_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_fifo.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_controller.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_byte_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_apb_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart.sv

/home/tops/1TOPS_MicroMind/obi/src/obi_pkg.sv
/home/tops/1TOPS_MicroMind/obi/src/apb_to_obi.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_register.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_modem.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_baudgen.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_rx.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_tx.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_interrupts.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_clkgen.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_tx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_rx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_bit_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_gateway.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/tlul/rtl/tlul_cmd_intg_chk.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/tlul/rtl/tlul_rsp_intg_gen.sv

/home/tops/1TOPS_MicroMind/soc_integration/rtl/tlul/rtl/tlul_err.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/tlul/rtl/tlul_adapter_reg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_target.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_reg_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint.sv

/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemStrbChecker.sv
/home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore/tb/SubsystemPinMonitor.sv
