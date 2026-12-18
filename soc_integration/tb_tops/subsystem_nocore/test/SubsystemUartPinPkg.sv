package SubsystemUartPinPkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import Axi4LiteMasterWriteSeqPkg::*;
  import Axi4LiteMasterReadSeqPkg::*;
  import MasterVIPSlaveIPEnvPkg::*;
  import MasterVIPSlaveIPTestPkg::*;

  // Pin-level 8N1 driver (rx) and monitor (tx)
  class uart_pin_agent extends uvm_agent;
    `uvm_component_utils(uart_pin_agent)
    virtual uartpin_if vif;
    int bit_clks = 64;          // 16 x divisor
    bit [7:0] got[$];           // bytes seen on tx
    int frames_tx, frames_rx, frame_errs;

    covergroup cg_uart with function sample(bit is_rx, bit [7:0] d);
      cp_dir:  coverpoint is_rx { bins tx = {0}; bins rx = {1}; }
      cp_data: coverpoint d { bins zero = {8'h00}; bins ones = {8'hFF};
                              bins alt[] = {8'h55, 8'hAA}; bins other = default; }
      x_dir_data: cross cp_dir, cp_data;
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      cg_uart = new();
    endfunction

    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual uartpin_if)::get(this, "", "uartpin_vif", vif))
        `uvm_fatal("UARTPIN", "uartpin_vif not set")
    endfunction

    task run_phase(uvm_phase phase);
      bit [7:0] d;
      wait (vif.rst_n === 1'b1);
      forever begin
        @(negedge vif.tx);
        repeat (bit_clks / 2) @(posedge vif.clk);
        if (vif.tx !== 1'b0) continue;                 // glitch, not a start bit
        for (int i = 0; i < 8; i++) begin
          repeat (bit_clks) @(posedge vif.clk);
          d[i] = vif.tx;
        end
        repeat (bit_clks) @(posedge vif.clk);
        if (vif.tx !== 1'b1) begin frame_errs++; `uvm_error("UARTPIN", "bad stop bit on tx") end
        got.push_back(d); frames_tx++; cg_uart.sample(0, d);
      end
    endtask

    task send(bit [7:0] d, bit bad_stop = 0);
      @(posedge vif.clk) vif.rx <= 1'b0;
      for (int i = 0; i < 8; i++) begin
        repeat (bit_clks) @(posedge vif.clk); vif.rx <= d[i];
      end
      repeat (bit_clks) @(posedge vif.clk); vif.rx <= !bad_stop;
      repeat (bit_clks) @(posedge vif.clk); vif.rx <= 1'b1;
      repeat (bit_clks) @(posedge vif.clk);
      frames_rx++; cg_uart.sample(1, d);
    endtask
  endclass

  class uart_bus_seq extends uvm_sequence;
    `uvm_object_utils(uart_bus_seq)
    `uvm_declare_p_sequencer(MasterVIPSlaveIPVirtualSequencer)
    virtual uartpin_if tap;
    int checks, fails;
    int max_dly = 0;   // 0 = VIP default delays

    function new(string name = "uart_bus_seq"); super.new(name); endfunction

    task pre_body();
      if (!uvm_config_db#(virtual uartpin_if)::get(null, "", "uartpin_vif", tap))
        `uvm_fatal("HWSEQ", "uartpin_vif not set")
    endtask

    task wr(bit [31:0] a, bit [31:0] d, output logic [1:0] resp);
      Axi4LiteMasterWrite32bitsTransferSeq s;
      int n = tap.b_count;
      s = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("wr");
      if (!s.randomize() with {
            awaddrSeq == a; wdataSeq == d; wstrbSeq == 4'hF;
            delayForAwvalidSeq < delayForWvalidSeq;
            (local::max_dly > 0) -> delayForWvalidSeq <= local::max_dly;
          }) `uvm_fatal("HWSEQ", "write randomize failed")
      s.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
      fork begin
        fork
          wait (tap.b_count != n);
          begin repeat (5000) @(posedge tap.clk);
                `uvm_fatal("HWSEQ", $sformatf("no B response, addr %08h", a)) end
        join_any
        disable fork;
      end join
      resp = tap.last_bresp;
    endtask

    task rd(bit [31:0] a, output bit [31:0] d, output logic [1:0] resp);
      Axi4LiteMasterRead32bitsTransferSeq s;
      int n = tap.r_count;
      s = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("rd");
      if (!s.randomize() with { araddrSeq == a; }) `uvm_fatal("HWSEQ", "read randomize failed")
      s.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
      fork begin
        fork
          wait (tap.r_count != n);
          begin repeat (5000) @(posedge tap.clk);
                `uvm_fatal("HWSEQ", $sformatf("no R response, addr %08h", a)) end
        join_any
        disable fork;
      end join
      d = tap.last_rdata; resp = tap.last_rresp;
    endtask

    task w(bit [31:0] a, bit [31:0] d);
      logic [1:0] r;
      wr(a, d, r);
      check(r === 2'b00, $sformatf("write %08h resp %0d", a, r));
    endtask

    task r(bit [31:0] a, output bit [31:0] d);
      logic [1:0] resp;
      rd(a, d, resp);
      check(resp === 2'b00, $sformatf("read %08h resp %0d", a, resp));
    endtask

    function void check(bit ok, string msg);
      checks++;
      if (!ok) begin fails++; `uvm_error("HWCHK", msg) end
    endfunction

    function void summary();
      `uvm_info("HWSUM", $sformatf("%s: checks=%0d fails=%0d", get_type_name(), checks, fails), UVM_NONE)
      if (checks == 0) `uvm_error("HWSUM", "no checks ran")
    endfunction
  endclass

  class SubsystemUartPinSeq extends uart_bus_seq;
    `uvm_object_utils(SubsystemUartPinSeq)
    uart_pin_agent agt;
    localparam bit [31:0] U = 32'h3000_0000, DATA = U + 'h00, IER = U + 'h04, FCR = U + 'h08,
                          LCR = U + 'h0C, MCR = U + 'h10, LSR = U + 'h14, PLIC_IP = 32'h3000_5000;
    int divisor = 4;    // must be 2 or more

    function new(string name = "SubsystemUartPinSeq"); super.new(name); endfunction

    task wait_lsr(int b);
      bit [31:0] d;
      for (int k = 0; k < 500; k++) begin
        r(LSR, d);
        if (d[b]) return;
      end
      check(0, $sformatf("LSR bit %0d never set", b));
    endtask

    task body();
      bit [31:0] d, lsr;
      bit [7:0] pat[$] = '{8'h00, 8'hFF, 8'h55, 8'hAA};
      repeat (12) pat.push_back($urandom_range(0, 255));

      agt.bit_clks = 16 * divisor;
      w(IER, 0); w(MCR, 0);
      w(LCR, 'h83); w(DATA, divisor); w(IER, 0);   // DLAB=1: DLL, DLM
      w(LCR, 'h03); w(FCR, 'h07);                  // 8N1, FIFOs on and cleared

      // TX: register write must appear on the pin
      foreach (pat[i]) begin
        wait_lsr(5);
        agt.got.delete();
        w(DATA, pat[i]);
        fork begin
          fork
            wait (agt.got.size() > 0);
            repeat (20 * agt.bit_clks) @(posedge tap.clk);
          join_any
          disable fork;
        end join
        check(agt.got.size() == 1 && agt.got[0] === pat[i],
              $sformatf("TX %02h not seen correctly (frames %0d)", pat[i], agt.got.size()));
      end

      // RX: pin frame must appear in the register, with no line errors
      foreach (pat[i]) begin
        agt.send(pat[i]);
        wait_lsr(0);
        r(LSR, lsr); r(DATA, d);
        check(d[7:0] === pat[i], $sformatf("RX sent %02h read %02h", pat[i], d[7:0]));
        check(lsr[4:1] == 0, $sformatf("RX %02h line status %02h", pat[i], lsr[7:0]));
      end

      // RX interrupt reaches PLIC source 1
      w(IER, 1);
      agt.send(8'h3C);
      r(PLIC_IP, d);
      check(d[1] === 1'b1, "RX data: PLIC source 1 not pending");
      r(DATA, d); w(IER, 0);

      // Bad stop bit sets framing error (LSR bit 3)
      w(FCR, 'h07);
      agt.send(8'hA5, 1);
      r(LSR, lsr);
      check(lsr[3] === 1'b1, $sformatf("framing error not flagged, LSR %02h", lsr[7:0]));

      summary();
    endtask
  endclass

  class SubsystemUartPinTest extends MasterVIPSlaveIPBaseTest;
    `uvm_component_utils(SubsystemUartPinTest)
    uart_pin_agent uagt;
    function new(string name = "SubsystemUartPinTest", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
      uagt = uart_pin_agent::type_id::create("uagt", this);
    endfunction
    task run_phase(uvm_phase phase);
      SubsystemUartPinSeq s = SubsystemUartPinSeq::type_id::create("s");
      phase.raise_objection(this);
      s.agt = uagt;
      s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      phase.drop_objection(this);
    endtask
  endclass
endpackage
