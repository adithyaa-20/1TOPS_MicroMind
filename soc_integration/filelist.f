// Include directories
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/apb
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/axi
+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/register_interface

// Packages first — always before any module that uses them
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/cf_math_pkg.sv

// Register interface
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/reg_err_slv.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/reg_interface/apb_to_reg.sv

// Common cells
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/lzc.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/rr_arb_tree.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/spill_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fall_through_register.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/fifo_v3.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/counter.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/addr_decode.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/onehot_to_bin.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/common_cells/sync.sv

// APB bus
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_intf.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/apb_err_slv.sv

// AXI bus
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_err_slv.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_mux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_demux.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_xbar.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/bus/axi_lite_to_apb.sv

// UART
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/apb_uart.sv

// GPIO
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_pkg.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_reg_top.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_input_stage.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_apb_wrap.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/gpio/src/gpio_apb_flat.sv

// SPI
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_clkgen.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_fifo.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_rx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_tx.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_controller.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/spi_master_apb_if.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/spi/apb_spi_master.sv

// I2C
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_defines.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_bit_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/i2c_master_byte_ctrl.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/i2c/apb_i2c.sv

// Timer
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/timer.sv
/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/timer/apb_timer.sv

// Top
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/peripheral_subsystem.v
/home/tops/1TOPS_MicroMind/soc_integration/rtl/top/soc_nocore.v
