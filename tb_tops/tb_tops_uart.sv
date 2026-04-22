`timescale 1ns/1ps
module tb_top;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import UartGlobalPkg::*;

  bit   clk;
  bit   rst_n;
  logic dut_sout;

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial begin
    rst_n = 1;
    repeat(2) @(posedge clk);
    rst_n = 0;
    repeat(5) @(posedge clk);
    rst_n = 1;
  end

  apb_if  uart_apb_if (clk, rst_n);
  UartIf  uartIf      (clk, rst_n);

  apb_uart dut (
    .CLK     (clk),
    .RSTN    (rst_n),
    .PSEL    (uart_apb_if.PSEL),
    .PENABLE (uart_apb_if.PENABLE),
    .PWRITE  (uart_apb_if.PWRITE),
    .PADDR   (uart_apb_if.PADDR[2:0]),
    .PWDATA  (uart_apb_if.PWDATA),
    .PRDATA  (uart_apb_if.PRDATA),
    .PREADY  (uart_apb_if.PREADY),
    .PSLVERR (uart_apb_if.PSLVERR),
    .SIN     (uartIf.tx),
    .SOUT    (dut_sout),
    .CTSN    (1'b0),
    .DSRN    (1'b0),
    .DCDN    (1'b0),
    .RIN     (1'b0),
    .INT     (),
    .OUT1N   (),
    .OUT2N   (),
    .RTSN    (),
    .DTRN    ()
  );

  initial begin
    force uartIf.rx = uartIf.tx;  // loopback for coverage
  end

  // -------------------------------------------------------
  // APB write task - configures DUT registers
  // -------------------------------------------------------
  task apb_write(input [31:0] addr, input [31:0] data);
    @(posedge clk);
    uart_apb_if.PSEL    = 1;
    uart_apb_if.PWRITE  = 1;
    uart_apb_if.PADDR   = addr;
    uart_apb_if.PWDATA  = data;
    uart_apb_if.PENABLE = 0;
    @(posedge clk);
    uart_apb_if.PENABLE = 1;
    @(posedge clk);
    while (!uart_apb_if.PREADY) @(posedge clk);
    uart_apb_if.PSEL    = 0;
    uart_apb_if.PENABLE = 0;
    uart_apb_if.PWRITE  = 0;
  endtask

  // -------------------------------------------------------
  // Configure DUT after reset
  // 9600 baud @ 100MHz → divisor = 651 = 0x028B
  // -------------------------------------------------------
  initial begin
    // initialise APB signals
    uart_apb_if.PSEL    = 0;
    uart_apb_if.PENABLE = 0;
    uart_apb_if.PWRITE  = 0;
    uart_apb_if.PADDR   = 0;
    uart_apb_if.PWDATA  = 0;

    // wait for reset to finish
    @(posedge rst_n);
    repeat(5) @(posedge clk);

    // Step 1: Enable divisor latch (DLAB=1) + 8 data bits, no parity, 1 stop
    apb_write(32'h03, 32'h83);   // LCR = 0x83

    // Step 2: Set baud rate divisor low byte (651 = 0x028B → DLL=0x8B)
    apb_write(32'h00, 32'h8B);   // DLL

    // Step 3: Set baud rate divisor high byte (0x02)
    apb_write(32'h01, 32'h02);   // DLM

    // Step 4: Disable divisor latch, keep 8N1
    apb_write(32'h03, 32'h03);   // LCR = 0x03

    // Step 5: Enable and reset TX+RX FIFO
    apb_write(32'h02, 32'h07);   // FCR = 0x07

    $display("[TB] DUT configured: 9600 baud, 8N1, FIFO enabled");
  end

  UartTxAgentBfm uartTxAgentBfm (uartIf);
  UartRxAgentBfm uartRxAgentBfm (uartIf);

  initial begin
    uvm_config_db #(virtual apb_if)::set(
      null, "*", "uart_apb_vif", uart_apb_if
    );
  end

  initial begin
    run_test();
  end

endmodule : tb_top
