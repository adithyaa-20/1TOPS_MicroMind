package UartIsrPkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import MasterVIPSlaveIPEnvPkg::*;
  import MasterVIPSlaveIPTestPkg::*;
  import SubsystemUartPinPkg::*;

  class SubsystemUartIsrSeq extends uart_bus_seq;
    `uvm_object_utils(SubsystemUartIsrSeq)
    uart_pin_agent agt;
    localparam bit [31:0] DATA = 32'h3000_0000, IER = 32'h3000_0004, ISR = 32'h3000_0008,
                          FCR = 32'h3000_0008, LCR = 32'h3000_000C, LSR = 32'h3000_0014;

    function new(string name = "SubsystemUartIsrSeq"); super.new(name); endfunction

    task isr(output bit [7:0] v);
      bit [31:0] d; r(ISR, d); v = d[7:0];
    endtask

    task wait_dr();
      bit [31:0] d;
      for (int k = 0; k < 500; k++) begin r(LSR, d); if (d[0]) return; end
      check(0, "data ready never set");
    endtask

    task body();
      bit [31:0] d, l; bit [7:0] v; bit found;
      agt.bit_clks = 64;
      w(IER, 0); w(LCR, 'h83); w(DATA, 4); w(IER, 0); w(LCR, 'h03);

      // A: receive-data-available, trigger level 1
      w(FCR, 'h07); w(IER, 1);
      agt.send(8'h5A); isr(v);
      check(v[3:1] === 3'b010, $sformatf("A: expected RDA (010), ISR=%02h", v));
      check(v[7:6] === 2'b11, $sformatf("A: FIFO-enabled bits wrong, ISR=%02h", v));
      r(DATA, d); check(d[7:0] === 8'h5A, $sformatf("A: data %02h", d[7:0]));
      isr(v); check(v[0] === 1'b1, $sformatf("A: interrupt still pending after read, ISR=%02h", v));

      // B: character timeout, trigger level 4, one byte
      w(FCR, 'h47);
      agt.send(8'h11); isr(v);
      check(v[3:1] !== 3'b010, $sformatf("B: RDA raised before trigger level, ISR=%02h", v));
      found = 0;
      for (int k = 0; k < 400 && !found; k++) begin isr(v); found = (v[3:1] === 3'b110); end
      check(found, "B: character timeout interrupt never appeared");
      r(DATA, d); check(d[7:0] === 8'h11, $sformatf("B: data %02h", d[7:0]));
      isr(v); check(v[0] === 1'b1, $sformatf("B: timeout not cleared by read, ISR=%02h", v));

      // C: four bytes reach the trigger level
      w(FCR, 'h47);
      for (int i = 0; i < 4; i++) agt.send(8'h20 + i);
      isr(v); check(v[3:1] === 3'b010, $sformatf("C: expected RDA at 4 bytes, ISR=%02h", v));
      for (int i = 0; i < 4; i++) begin
        r(DATA, d); check(d[7:0] === 8'(8'h20 + i), $sformatf("C: byte %0d = %02h", i, d[7:0]));
      end

      // D: error bits must clear when LSR is read
      w(FCR, 'h07); w(IER, 0);
      agt.send(8'hA5, 1);
      r(LSR, l); check(l[3] === 1'b1, $sformatf("D: framing error not set, LSR=%02h", l[7:0]));
      r(LSR, l); check(l[4:1] === 4'b0, $sformatf("D: error bits not cleared by reading LSR, LSR=%02h", l[7:0]));
      r(DATA, d);

      // E: FIFO disabled: a good character must not set error flags, a bad one must set framing
      w(FCR, 'h00);
      agt.send(8'h3C); wait_dr();
      r(LSR, l); check(l[4:1] === 4'b0, $sformatf("E: error flags on a good character, LSR=%02h", l[7:0]));
      r(DATA, d); check(d[7:0] === 8'h3C, $sformatf("E: data %02h", d[7:0]));
      agt.send(8'h5A, 1);
      r(LSR, l); check(l[3] === 1'b1, $sformatf("E: framing error not set, LSR=%02h", l[7:0]));
      r(DATA, d);

      `uvm_info("HWSUM", $sformatf("checks=%0d fails=%0d", checks, fails), UVM_NONE)
    endtask
  endclass

  class SubsystemUartIsrTest extends MasterVIPSlaveIPBaseTest;
    `uvm_component_utils(SubsystemUartIsrTest)
    uart_pin_agent uagt;
    function new(string name = "SubsystemUartIsrTest", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
      uagt = uart_pin_agent::type_id::create("uagt", this);
    endfunction
    task run_phase(uvm_phase phase);
      SubsystemUartIsrSeq s = SubsystemUartIsrSeq::type_id::create("s");
      phase.raise_objection(this);
      s.agt = uagt;
      s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      phase.drop_objection(this);
    endtask
  endclass
endpackage
