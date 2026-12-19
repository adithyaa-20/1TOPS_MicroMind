interface spipin_if;
  logic        clk, csn, sdo;
  logic        sdi = 1'b0;
  logic [31:0] miso_word = '0;
  bit          cap[$];
  int          frames = 0;
  bit [127:0]  last_bits;
  int          last_n = 0;
endinterface

package SpiPinPkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import MasterVIPSlaveIPEnvPkg::*;
  import MasterVIPSlaveIPTestPkg::*;
  import SubsystemUartPinPkg::*;

  class SubsystemSpiPinSeq extends uart_bus_seq;
    `uvm_object_utils(SubsystemSpiPinSeq)
    virtual spipin_if s;
    localparam bit [31:0] B = 32'h3000_2000,
      STATUS = B+'h00, CLKDIV = B+'h04, SPICMD = B+'h08, SPIADR = B+'h0C, SPILEN = B+'h10,
      SPIDUM = B+'h14, TXFIFO = B+'h18, RXFIFO = B+'h20, INTCFG = B+'h24,
      PRIO4 = 32'h3000_5018, PIP = 32'h3000_5000, PIE = 32'h3000_5030,
      PTH = 32'h3000_5034, PCC = 32'h3000_5038;

    covergroup cg_spi with function sample(int bits, bit rd);
      cp_len: coverpoint bits { bins b8 = {8}; bins b16 = {16}; bins b24 = {24}; bins b32 = {32}; bins b64 = {64}; bins other = default; }
      cp_dir: coverpoint rd   { bins write = {0}; bins read = {1}; }
      x_len_dir: cross cp_len, cp_dir;
    endgroup

    function new(string name = "SubsystemSpiPinSeq");
      super.new(name);
      cg_spi = new();
    endfunction

    task wait_frame(int n0);
      for (int k = 0; k < 40000 && s.frames == n0; k++) @(posedge tap.clk);
      check(s.frames != n0, "no SPI frame seen on the pins");
      repeat (20) @(posedge tap.clk);
    endtask

    function bit [127:0] build(bit [31:0] cmd, int cl, bit [31:0] adr, int al, bit [31:0] d0, bit [31:0] d1, int dl, output int n);
      bit [127:0] v = '0; int p = 0;
      for (int i = 0; i < cl; i++) begin v[127-p] = cmd[31-i]; p++; end
      for (int i = 0; i < al; i++) begin v[127-p] = adr[31-i]; p++; end
      for (int i = 0; i < dl; i++) begin v[127-p] = (i < 32) ? d0[31-i] : d1[63-i]; p++; end
      n = p; return v;
    endfunction

    task do_write(bit [31:0] cmd, int cl, bit [31:0] adr, int al, bit [31:0] d0, bit [31:0] d1, int dl);
      bit [127:0] e; int n, n0 = s.frames;
      e = build(cmd, cl, adr, al, d0, d1, dl, n);
      w(CLKDIV, 4);
      w(SPICMD, cmd); w(SPIADR, adr);
      w(SPILEN, (dl << 16) | (al << 8) | cl);
      w(TXFIFO, d0); if (dl > 32) w(TXFIFO, d1);
      w(STATUS, 32'h102);
      wait_frame(n0);
      check(s.last_n == n, $sformatf("write: %0d bits on pins, expected %0d", s.last_n, n));
      check(s.last_bits === e, $sformatf("write: pins %032h expected %032h", s.last_bits, e));
      cg_spi.sample(n, 0);
    endtask

    task do_read(bit [31:0] word, int dl);
      bit [31:0] d, exp, got; int n0 = s.frames;
      s.miso_word = word;
      w(CLKDIV, 4);
      w(SPICMD, 0); w(SPIADR, 0); w(SPILEN, dl << 16);
      w(STATUS, 32'h101);
      wait_frame(n0);
      check(s.last_n == dl, $sformatf("read: %0d clocks on pins, expected %0d", s.last_n, dl));
      r(RXFIFO, d);
      exp = word >> (32 - dl);
      got = (dl == 32) ? d : (d & ((32'h1 << dl) - 1));
      check(got === exp, $sformatf("read %0d bits: RXFIFO %08h, expected %08h (slave sent %08h)", dl, d, exp, word));
      cg_spi.sample(dl, 1);
    endtask

    task body();
      bit [31:0] d;
      w(PRIO4, 1); w(PTH, 0); w(PIE, 32'h10);

      do_write(0, 0, 0, 0, 32'hA5C3_5A3C, 0, 32);
      r(PIP, d); check(d[4] === 1'b1, "end of transfer: PLIC source 4 not pending");
      r(PCC, d); check(d === 4, $sformatf("claim returned %0d, expected 4", d));
      w(PCC, 4);
      do_write(0, 0, 0, 0, 32'hBEEF_0000, 0, 16);
      do_write(0, 0, 0, 0, 32'h8100_0000, 0, 8);
      do_write(0, 0, 0, 0, 32'h1234_5600, 0, 24);
      do_write(0, 0, 0, 0, 32'hDEAD_BEEF, 32'hCAFE_F00D, 64);
      do_write(32'hA500_0000, 8, 32'h1234_0000, 16, 32'h0F0F_0F0F, 0, 32);

      do_read(32'hC35A_96E1, 32);
      do_read(32'hABCD_0000, 16);
      do_read(32'h5500_0000, 8);

      w(PIE, 0);
      `uvm_info("HWSUM", $sformatf("checks=%0d fails=%0d", checks, fails), UVM_NONE)
    endtask
  endclass

  class SubsystemSpiPinTest extends MasterVIPSlaveIPBaseTest;
    `uvm_component_utils(SubsystemSpiPinTest)
    function new(string name = "SubsystemSpiPinTest", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
    endfunction
    task run_phase(uvm_phase phase);
      SubsystemSpiPinSeq q = SubsystemSpiPinSeq::type_id::create("q");
      if (!uvm_config_db#(virtual spipin_if)::get(this, "", "spipin_vif", q.s))
        `uvm_fatal("SPIPIN", "spipin_vif not set")
      phase.raise_objection(this);
      q.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module SpiPinHook;
  import uvm_pkg::*;
  import SpiPinPkg::*;
  spipin_if s();
  int idx;

  assign s.clk = SubsystemHdlTop.dut.clk_i;
  assign s.csn = SubsystemHdlTop.dut.spi_csn0_o;
  assign s.sdo = SubsystemHdlTop.dut.spi_sdo0_o;
  wire spi_clk = SubsystemHdlTop.dut.spi_clk_o;

  always @(posedge spi_clk) if (s.csn === 1'b0) s.cap.push_back(s.sdo);
  always @(negedge s.csn) begin s.cap.delete(); idx = 0; s.sdi = s.miso_word[31]; idx = 1; end
  always @(negedge spi_clk) if (s.csn === 1'b0) begin
    s.sdi = (idx < 32) ? s.miso_word[31-idx] : 1'b0; idx++;
  end
  always @(posedge s.csn) if (s.cap.size() > 0) begin
    s.last_bits = '0;
    foreach (s.cap[i]) s.last_bits[127-i] = s.cap[i];
    s.last_n = s.cap.size();
    s.frames++;
  end

  initial begin
    if ($test$plusargs("PIN_HOOKS")) force SubsystemHdlTop.dut.spi_sdi0_i = s.sdi;
    uvm_config_db#(virtual spipin_if)::set(null, "*", "spipin_vif", s);
  end
endmodule
