// 6.1 (TP-6.1-03): passive pin monitors for the UART, GPIO, SPI and I2C pins of soc_top.
// Bound into soc_top. It drives nothing. Findings are printed as PINMON_* lines.
module SubsystemPinMonitor #(
  parameter int GPIO_WIDTH     = 32,
  parameter bit OE_ACTIVE_HIGH = 1'b0   // I2C: oe=1 means the master drives the line
)(
  input logic                  clk_i,
  input logic                  rst_ni,
  input logic                  uart_rx_i,
  input logic                  uart_tx_o,
  input logic [GPIO_WIDTH-1:0] gpio_in_i,
  input logic [GPIO_WIDTH-1:0] gpio_out_o,
  input logic [GPIO_WIDTH-1:0] gpio_tx_en_o,
  input logic                  spi_clk_o,
  input logic                  spi_csn0_o,
  input logic                  spi_sdo0_o,
  input logic                  spi_sdi0_i,
  input logic                  i2c_scl_i,
  input logic                  i2c_scl_o,
  input logic                  i2c_scl_oe_o,
  input logic                  i2c_sda_i,
  input logic                  i2c_sda_o,
  input logic                  i2c_sda_oe_o
);

  // Start checking 64 clocks after reset is released.
  logic armed;
  int unsigned hold;
  always @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin hold <= 0; armed <= 1'b0; end
    else if (!armed) begin
      hold <= hold + 1;
      if (hold >= 64) armed <= 1'b1;
    end
  end

  // ---------------- X/Z check on outputs that must be defined ----------------
  int unsigned n_x;
  always @(posedge clk_i) if (armed) begin
    if ($isunknown({uart_tx_o, gpio_out_o, gpio_tx_en_o, spi_csn0_o, i2c_scl_oe_o, i2c_sda_oe_o})) begin
      n_x++;
      if (n_x <= 5) $error("PINMON: X or Z on a UART/GPIO/SPI/I2C output after reset at %0t", $time);
    end
  end

  // ---------------- UART ----------------
  int unsigned n_uart_start, n_uart_rx_edges;
  realtime     t_uart_fall, uart_min_low;
  initial uart_min_low = 0.0;
  always @(negedge uart_tx_o) if (armed) begin
    n_uart_start++;
    t_uart_fall = $realtime;
  end
  always @(posedge uart_tx_o) if (armed && t_uart_fall > 0.0) begin
    if (uart_min_low == 0.0 || ($realtime - t_uart_fall) < uart_min_low)
      uart_min_low = $realtime - t_uart_fall;
  end
  always @(uart_rx_i) if (armed) n_uart_rx_edges++;

  // ---------------- GPIO ----------------
  logic [GPIO_WIDTH-1:0] prev_out, prev_en, prev_in;
  logic [GPIO_WIDTH-1:0] tog_out, tog_en, tog_in;
  initial begin tog_out = '0; tog_en = '0; tog_in = '0; end
  always @(posedge clk_i) begin
    if (armed) begin
      tog_out <= tog_out | (gpio_out_o    ^ prev_out);
      tog_en  <= tog_en  | (gpio_tx_en_o  ^ prev_en);
      tog_in  <= tog_in  | (gpio_in_i     ^ prev_in);
    end
    prev_out <= gpio_out_o;
    prev_en  <= gpio_tx_en_o;
    prev_in  <= gpio_in_i;
  end

  // ---------------- SPI ----------------
  int unsigned n_spi_xfer, n_spi_clks, n_spi_clk_in_xfer, n_spi_nonbyte, n_spi_clk_idle, n_sdo_one, n_sdo_zero;
  logic spi_active;
  initial spi_active = 1'b0;
  always @(negedge spi_csn0_o) if (armed) begin
    n_spi_xfer++;
    n_spi_clk_in_xfer = 0;
    spi_active = 1'b1;
  end
  always @(posedge spi_clk_o) if (armed) begin
    n_spi_clks++;
    if (spi_csn0_o === 1'b0) begin
      n_spi_clk_in_xfer++;
      if (spi_sdo0_o === 1'b1) n_sdo_one++; else n_sdo_zero++;
    end else begin
      n_spi_clk_idle++;
      if (n_spi_clk_idle <= 3) $warning("PINMON: SPI clock toggled while CSN0 is high at %0t", $time);
    end
  end
  always @(posedge spi_csn0_o) if (armed && spi_active) begin
    spi_active = 1'b0;
    if (n_spi_clk_in_xfer % 8 != 0) n_spi_nonbyte++;
  end

  // ---------------- I2C (open drain: released line reads 1) ----------------
  wire scl_drv = OE_ACTIVE_HIGH ? i2c_scl_oe_o : ~i2c_scl_oe_o;
  wire sda_drv = OE_ACTIVE_HIGH ? i2c_sda_oe_o : ~i2c_sda_oe_o;
  wire scl_l = scl_drv ? i2c_scl_o : 1'b1;
  wire sda_l = sda_drv ? i2c_sda_o : 1'b1;

  int unsigned n_i2c_start, n_i2c_stop, n_i2c_scl, n_i2c_bytes, n_i2c_ack, n_i2c_nack, n_i2c_partial;
  int unsigned i2c_bits;
  logic i2c_in_frame;
  initial i2c_in_frame = 1'b0;

  always @(negedge sda_l) if (armed && scl_l === 1'b1) begin
    n_i2c_start++;
    i2c_in_frame = 1'b1;
    i2c_bits = 0;
  end
  always @(posedge sda_l) if (armed && scl_l === 1'b1 && i2c_in_frame) begin
    n_i2c_stop++;
    i2c_in_frame = 1'b0;
    if (i2c_bits % 9 != 0) n_i2c_partial++;
  end
  always @(posedge scl_l) if (armed) begin
    n_i2c_scl++;
    if (i2c_in_frame) begin
      i2c_bits++;
      if (i2c_bits % 9 == 0) begin
        n_i2c_bytes++;
        if (i2c_sda_i === 1'b0) n_i2c_ack++; else n_i2c_nack++;
      end
    end
  end

  // ---------------- Summary ----------------
  final begin
    $display("PINMON_UART: tx_start_edges=%0d rx_edges=%0d min_low_pulse_ns=%0.1f",
             n_uart_start, n_uart_rx_edges, uart_min_low);
    $display("PINMON_GPIO: out_toggled=0x%08h txen_toggled=0x%08h in_toggled=0x%08h",
             tog_out, tog_en, tog_in);
    $display("PINMON_SPI: transfers=%0d clocks=%0d sdo_ones=%0d sdo_zeros=%0d non_byte_transfers=%0d clk_while_csn_high=%0d",
             n_spi_xfer, n_spi_clks, n_sdo_one, n_sdo_zero, n_spi_nonbyte, n_spi_clk_idle);
    $display("PINMON_I2C: start=%0d stop=%0d scl_rises=%0d bytes=%0d ack=%0d nack=%0d partial_frames=%0d",
             n_i2c_start, n_i2c_stop, n_i2c_scl, n_i2c_bytes, n_i2c_ack, n_i2c_nack, n_i2c_partial);
    $display("PINMON_RESULT: %s x_errors=%0d", (n_x == 0) ? "PASS" : "FAIL", n_x);
  end
endmodule

bind soc_top SubsystemPinMonitor #(.GPIO_WIDTH(GPIO_WIDTH)) u_pin_mon (
  .clk_i        (clk_i),
  .rst_ni       (rst_ni),
  .uart_rx_i    (uart_rx_i),
  .uart_tx_o    (uart_tx_o),
  .gpio_in_i    (gpio_in_i),
  .gpio_out_o   (gpio_out_o),
  .gpio_tx_en_o (gpio_tx_en_o),
  .spi_clk_o    (spi_clk_o),
  .spi_csn0_o   (spi_csn0_o),
  .spi_sdo0_o   (spi_sdo0_o),
  .spi_sdi0_i   (spi_sdi0_i),
  .i2c_scl_i    (i2c_scl_i),
  .i2c_scl_o    (i2c_scl_o),
  .i2c_scl_oe_o (i2c_scl_oe_o),
  .i2c_sda_i    (i2c_sda_i),
  .i2c_sda_o    (i2c_sda_o),
  .i2c_sda_oe_o (i2c_sda_oe_o)
);
