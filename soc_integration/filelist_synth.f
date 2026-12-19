// ================================================================
// 1TOPS MicroMind SoC — Complete Filelist

// ── Include directories ─────────────────────────────────────────
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/apb
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/axi
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/register_interface
+incdir+/home/tops/1TOPS_MicroMind/obi/include
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c
// ── Packages — must come before any file that imports them ──────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/cf_math_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/cb_filter_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/ecc_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/cdc_reset_ctrlr_pkg.sv
/home/tops/1TOPS_MicroMind/obi/src/obi_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_pkg.sv
// ── TLUL and PLIC packages — before rv_plic files ───────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/top_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/tlul_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_reg_pkg.sv
// ── CLINT package — before clint files ─────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_reg_pkg.sv
// ── Register interface ──────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_err_slv.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/apb_to_reg.sv
// ── Common cells ────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/lzc.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/rr_arb_tree.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/spill_register_flushable.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/spill_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fall_through_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fifo_v3.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/delta_counter.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/counter.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/addr_decode.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/onehot_to_bin.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/sync.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/addr_decode_dync.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/shift_reg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/popcount.sv
// ── APB bus ─────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_err_slv.sv
// ── AXI-Lite bus ────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_err_slv.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_mux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_to_axi.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_xbar.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_to_apb.sv
// ── UART ────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/obi/src/apb_to_obi.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_baudgen.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_interrupts.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_modem.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_rx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart_tx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_uart.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_mux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_to_apb.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi_xbar.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart.sv
// ── GPIO ────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/tech_cells/tc_clk.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_input_stage.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_apb_wrap.sv
// ── SPI ─────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_clkgen.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_fifo.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_rx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_tx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_controller.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_apb_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/apb_spi_master.sv
// ── I2C ─────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_defines.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_bit_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_byte_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/apb_i2c.sv
// ── Timer ────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/timer.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/apb_timer.sv
// ── PLIC ─────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/prim_subreg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/prim_subreg_ext.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_gateway.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_target.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/rv_plic.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/rv_plic/rtl/plic_apb_wrap.sv
// ── CLINT ────────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/clint/src/clint_apb_wrap.sv
// ── Top level ────────────────────────────────────────────────────
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/core_memory_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/peripheral_subsystem.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/core_memory_subsystem.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/rst_sync.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/soc_top.sv
