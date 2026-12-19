interface gpiopin_if;
  logic [31:0] in = '0;
  logic [31:0] out, oe;
endinterface

package GpioPinPkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import MasterVIPSlaveIPEnvPkg::*;
  import MasterVIPSlaveIPTestPkg::*;
  import SubsystemUartPinPkg::*;

  class SubsystemGpioPinSeq extends uart_bus_seq;
    `uvm_object_utils(SubsystemGpioPinSeq)
    virtual gpiopin_if g;
    localparam bit [31:0] B = 32'h3000_1000,
      MODE0 = B+'h008, MODE1 = B+'h00C, EN = B+'h080, IN = B+'h100, OUT = B+'h180,
      SET = B+'h200, CLR = B+'h280, TGL = B+'h300, RISE_EN = B+'h380, FALL_EN = B+'h400,
      STAT = B+'h580, RISE_ST = B+'h600, FALL_ST = B+'h680,
      PRIO2 = 32'h3000_5010, PIP = 32'h3000_5000, PIE = 32'h3000_5030,
      PTH = 32'h3000_5034, PCC = 32'h3000_5038;

    covergroup cg_gpio with function sample(int pin, bit fall);
      cp_pin:  coverpoint pin  { bins p[] = {[0:31]}; }
      cp_edge: coverpoint fall { bins rise = {0}; bins fell = {1}; }
      x_pin_edge: cross cp_pin, cp_edge;
    endgroup

    function new(string name = "SubsystemGpioPinSeq");
      super.new(name);
      cg_gpio = new();
    endfunction

    task settle(); repeat (10) @(posedge tap.clk); endtask

    task irq_check(int pin, bit fall);
      bit [31:0] d, m = 32'h1 << pin;
      g.in = fall ? m : 32'h0; settle();
      w(STAT, 32'hFFFF_FFFF);
      w(fall ? FALL_EN : RISE_EN, m);
      g.in = fall ? 32'h0 : m; settle();
      r(fall ? FALL_ST : RISE_ST, d);
      check(d === m, $sformatf("pin %0d fall=%0d status %08h", pin, fall, d));
      r(PIP, d);  check(d[2] === 1'b1, $sformatf("pin %0d: PLIC source 2 not pending", pin));
      r(PCC, d);  check(d === 2, $sformatf("pin %0d: claim returned %0d", pin, d));
      w(fall ? FALL_EN : RISE_EN, 0);
      w(STAT, 32'hFFFF_FFFF);
      w(PCC, 2);
      r(PIP, d);  check(d[2] === 1'b0, $sformatf("pin %0d: source 2 still pending", pin));
      cg_gpio.sample(pin, fall);
    endtask

    task body();
      bit [31:0] d, exp, x;
      bit [31:0] pat[6] = '{32'h0, 32'hFFFF_FFFF, 32'h5555_5555, 32'hAAAA_AAAA, 32'h0F0F_0F0F, 32'h1234_ABCD};
      w(RISE_EN, 0); w(FALL_EN, 0); w(EN, 32'hFFFF_FFFF);

      w(MODE0, 32'h5555_5555); w(MODE1, 32'h5555_5555); settle();
      check(g.oe === 32'hFFFF_FFFF, $sformatf("output enable %08h", g.oe));
      foreach (pat[i]) begin
        w(OUT, pat[i]); settle();
        check(g.out === pat[i], $sformatf("OUT %08h, pins %08h", pat[i], g.out));
      end
      w(OUT, 0); exp = 0;
      repeat (8) begin
        x = $urandom(); w(SET, x); exp |= x;  settle(); check(g.out === exp, "SET wrong");
        x = $urandom(); w(CLR, x); exp &= ~x; settle(); check(g.out === exp, "CLEAR wrong");
        x = $urandom(); w(TGL, x); exp ^= x;  settle(); check(g.out === exp, "TOGGLE wrong");
      end

      w(MODE0, 0); w(MODE1, 0); settle();
      check(g.oe === 32'h0, $sformatf("input mode, output enable %08h", g.oe));
      foreach (pat[i]) begin
        g.in = pat[i]; settle();
        r(IN, d);
        check(d === pat[i], $sformatf("pins %08h, IN %08h", pat[i], d));
      end

      g.in = 0; settle();
      w(STAT, 32'hFFFF_FFFF);
      w(PRIO2, 1); w(PTH, 0); w(PIE, 32'h4);
      for (int p = 0; p < 32; p++) begin irq_check(p, 0); irq_check(p, 1); end

      g.in = 0; settle(); g.in = 32'h1; settle();
      r(PIP, d); check(d[2] === 1'b0, "masked edge raised an interrupt");
      w(PIE, 0); g.in = 0;
      `uvm_info("HWSUM", $sformatf("checks=%0d fails=%0d", checks, fails), UVM_NONE)
    endtask
  endclass

  class SubsystemGpioPinTest extends MasterVIPSlaveIPBaseTest;
    `uvm_component_utils(SubsystemGpioPinTest)
    function new(string name = "SubsystemGpioPinTest", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
    endfunction
    task run_phase(uvm_phase phase);
      SubsystemGpioPinSeq s = SubsystemGpioPinSeq::type_id::create("s");
      if (!uvm_config_db#(virtual gpiopin_if)::get(this, "", "gpio_vif", s.g))
        `uvm_fatal("GPIOPIN", "gpio_vif not set")
      phase.raise_objection(this);
      s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module GpioPinHook;
  import uvm_pkg::*;
  import GpioPinPkg::*;
  gpiopin_if g();
  assign g.out = SubsystemHdlTop.dut.gpio_out_o;
  assign g.oe  = SubsystemHdlTop.dut.gpio_tx_en_o;
  initial begin
    if ($test$plusargs("PIN_HOOKS")) force SubsystemHdlTop.dut.gpio_in_i = g.in;
    uvm_config_db#(virtual gpiopin_if)::set(null, "*", "gpio_vif", g);
  end
endmodule
