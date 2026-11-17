interface memmap_decode_if(input logic clk);

  logic        rst_n;
  logic [31:0] paddr;
  logic        psel;
  logic        penable;
  logic        pready;

  // [6:0] = CLINT, PLIC, TIMER, I2C, SPI, GPIO, UART
  logic [6:0]  selects;

endinterface
