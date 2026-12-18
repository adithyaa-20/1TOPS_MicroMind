`ifndef SUBSYSTEMFIELDSWEEPSEQ_INCLUDED_
`define SUBSYSTEMFIELDSWEEPSEQ_INCLUDED_

// Directed writes that reach the field/cross bins random register access cannot.
// Every register touched is restored to its idle value. I2C CMD is written only with the core disabled.
class SubsystemFieldSweepSeq extends SubsystemRegBaseSeq;
  `uvm_object_utils(SubsystemFieldSweepSeq)

  localparam bit [31:0] UB = 32'h3000_0000, GB = 32'h3000_1000, SB = 32'h3000_2000,
                        IB = 32'h3000_3000, TB = 32'h3000_4000, PB = 32'h3000_5000, CB = 32'h3001_0000;

  function new(string name = "SubsystemFieldSweepSeq");
    super.new(name);
  endfunction

  virtual task body();
    // ---- UART ----
    for (int l = 0; l < 128; l++) wrc(UB + 32'h0C, l);
    wrc(UB + 32'h0C, 32'h80);  wrc(UB + 32'h0C, 32'h00);
    for (int v = 0; v < 16; v++) wrc(UB + 32'h04, v);   wrc(UB + 32'h04, 0);
    for (int v = 0; v < 32; v++) wrc(UB + 32'h10, v);   wrc(UB + 32'h10, 0);
    for (int tl = 0; tl < 4; tl++) for (int lo = 0; lo < 8; lo++) wrc(UB + 32'h08, (tl << 6) | lo);
    wrc(UB + 32'h08, 0);
    // ---- GPIO ----
    for (int c = 0; c < 4; c++) wrc(GB + 32'h004, c);   wrc(GB + 32'h004, 0);
    for (int m = 0; m < 4; m++) begin
      wrc(GB + 32'h008, 32'(m) * 32'h5555_5555);
      wrc(GB + 32'h00C, 32'(m) * 32'h5555_5555);
    end
    wrc(GB + 32'h008, 0);  wrc(GB + 32'h00C, 0);
    wrc(GB + 32'h080, 32'hFFFF_FFFF);  wrc(GB + 32'h080, 32'h1);  wrc(GB + 32'h080, 0);
    foreach (GIE[k]) begin wrc(GB + GIE[k], 32'hFFFF_FFFF); wrc(GB + GIE[k], 0); end
    foreach (GST[k]) wrc(GB + GST[k], 32'hFFFF_FFFF);
    foreach (GOP[k]) begin wrc(GB + GOP[k], 32'h1); wrc(GB + GOP[k], 32'h0); end
    wrc(GB + 32'h180, 32'h1);  wrc(GB + 32'h180, 0);
    // ---- Timer ----
    for (int id = 0; id < 2; id++) begin
      for (int pre = 0; pre < 8; pre++) for (int en = 0; en < 2; en++)
        wrc(TB + id*16 + 4, en | (pre << 3));
      wrc(TB + id*16 + 4, 0);
      wrc(TB + id*16 + 8, 0);  wrc(TB + id*16 + 8, 1);  wrc(TB + id*16 + 8, 0);
    end
    // ---- I2C ----
    foreach (IPRE[k]) wrc(IB + 32'h00, IPRE[k]);
    wrc(IB + 32'h00, 0);
    foreach (ICTL[k]) wrc(IB + 32'h04, ICTL[k]);
    wrc(IB + 32'h04, 0);
    for (int hi = 0; hi < 16; hi++) wrc(IB + 32'h14, hi << 4);   // core disabled: write has no effect on the bus
    // ---- SPI ----
    foreach (SDIV[k]) wrc(SB + 32'h04, SDIV[k]);
    wrc(SB + 32'h04, 0);
    foreach (SINT[k]) wrc(SB + 32'h24, SINT[k]);
    wrc(SB + 32'h24, 0);
    foreach (SLEN[k]) wrc(SB + 32'h10, SLEN[k]);
    wrc(SB + 32'h10, 0);
    // ---- PLIC ----
    for (int s = 0; s < 10; s++) begin
      for (int p = 0; p < 8; p++) wrc(PB + 32'h08 + s*4, p);
      wrc(PB + 32'h08 + s*4, 0);
    end
    for (int t = 0; t < 8; t++) wrc(PB + 32'h34, t);   wrc(PB + 32'h34, 0);
    for (int b = 0; b < 10; b++) wrc(PB + 32'h30, 32'h1 << b);  wrc(PB + 32'h30, 0);
    for (int b = 0; b < 10; b++) wrc(PB + 32'h04, 32'h1 << b);  wrc(PB + 32'h04, 0);
    // ---- CLINT ----
    wrc(CB + 32'h0, 1);  wrc(CB + 32'h0, 0);  wrc(CB + 32'h4, 1);  wrc(CB + 32'h4, 0);
    for (int k = 0; k < 4; k++) begin
      wrc(CB + 32'h4000 + k*4, 0);
      wrc(CB + 32'h4000 + k*4, 1);
      wrc(CB + 32'h4000 + k*4, 32'hFFFF_FFFF);   // restored to "never fires"
    end
    wrc(CB + 32'hBFF8, 0);  wrc(CB + 32'hBFFC, 0);
    `uvm_info("SWEEP_SUM", $sformatf("sweep done: checks pass=%0d fail=%0d", n_pass, n_fail), UVM_LOW)
  endtask

  // offset tables
  localparam bit [31:0] GIE[4] = '{32'h380, 32'h400, 32'h480, 32'h500};
  localparam bit [31:0] GST[5] = '{32'h580, 32'h600, 32'h680, 32'h700, 32'h780};
  localparam bit [31:0] GOP[3] = '{32'h200, 32'h280, 32'h300};
  localparam bit [31:0] IPRE[5] = '{32'h0, 32'h1, 32'h00FF, 32'h0100, 32'hFFFF};
  localparam bit [31:0] ICTL[4] = '{32'h00, 32'h40, 32'h80, 32'hC0};
  localparam bit [31:0] SDIV[7] = '{32'h0, 32'h1, 32'h2, 32'hF, 32'h10, 32'hFE, 32'hFF};
  localparam bit [31:0] SINT[4] = '{32'h8000_0000, 32'h4000_0000, 32'hC000_0000, 32'h0};
  localparam bit [31:0] SLEN[3] = '{32'h0, 32'h0004_0808, 32'h0200_2828};
endclass : SubsystemFieldSweepSeq

`endif
