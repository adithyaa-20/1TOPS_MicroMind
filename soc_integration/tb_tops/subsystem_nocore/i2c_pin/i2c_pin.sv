interface i2cpin_if;
  bit [7:0] mem[256];
  int  wbytes = 0, addr_acks = 0, addr_nacks = 0;
endinterface

package I2cPinPkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import MasterVIPSlaveIPEnvPkg::*;
  import MasterVIPSlaveIPTestPkg::*;
  import SubsystemUartPinPkg::*;

  class SubsystemI2cPinSeq extends uart_bus_seq;
    `uvm_object_utils(SubsystemI2cPinSeq)
    virtual i2cpin_if v;
    localparam bit [31:0] B = 32'h3000_3000,
      PRE = B+'h00, CTRL = B+'h04, RX = B+'h08, STAT = B+'h0C, TX = B+'h10, CMD = B+'h14,
      PRIO5 = 32'h3000_501C, PIP = 32'h3000_5000, PIE = 32'h3000_5030,
      PTH = 32'h3000_5034, PCC = 32'h3000_5038;
    localparam bit [6:0] SADDR = 7'h50;

    covergroup cg_i2c with function sample(bit rd, bit nack);
      cp_dir:  coverpoint rd   { bins write = {0}; bins read = {1}; }
      cp_nack: coverpoint nack { bins acked = {0}; bins nacked = {1}; }
      x_dir_nack: cross cp_dir, cp_nack;
    endgroup

    function new(string name = "SubsystemI2cPinSeq");
      super.new(name);
      cg_i2c = new();
    endfunction

    task cmd(bit [7:0] c, output bit nack, input bit keep_irq = 0);
      bit [31:0] d;
      w(CMD, c);
      for (int k = 0; k < 4000; k++) begin
        r(STAT, d);
        if (d[0]) break;
      end
      check(d[0] === 1'b1, $sformatf("command %02h never completed", c));
      check(d[5] === 1'b0, "arbitration lost");
      nack = d[7];
      if (!keep_irq) w(CMD, 8'h01);
    endtask

    task body();
      bit [31:0] d; bit nk;
      bit [7:0] data[3] = '{8'hA5, 8'h3C, 8'hF0};
      foreach (v.mem[i]) v.mem[i] = 8'(i * 3 + 1);

      w(PRE, 3); w(CTRL, 8'h80);

      w(TX, {SADDR, 1'b0}); cmd(8'h90, nk); check(!nk, "address not acknowledged"); cg_i2c.sample(0, nk);
      w(TX, 8'h10);         cmd(8'h10, nk); check(!nk, "pointer byte not acknowledged");
      foreach (data[i]) begin
        w(TX, data[i]);     cmd((i == 2) ? 8'h50 : 8'h10, nk);
        check(!nk, $sformatf("data byte %0d not acknowledged", i));
      end
      check(v.wbytes == 3, $sformatf("slave stored %0d bytes, expected 3", v.wbytes));
      foreach (data[i])
        check(v.mem[8'h10 + i] === data[i], $sformatf("slave mem[%0h] = %02h, expected %02h", 8'h10 + i, v.mem[8'h10 + i], data[i]));

      w(TX, {SADDR, 1'b0}); cmd(8'h90, nk); check(!nk, "address (write) not acknowledged");
      w(TX, 8'h10);         cmd(8'h10, nk);
      w(TX, {SADDR, 1'b1}); cmd(8'h90, nk); check(!nk, "address (read) not acknowledged"); cg_i2c.sample(1, nk);
      foreach (data[i]) begin
        cmd((i == 2) ? 8'h68 : 8'h20, nk);
        r(RX, d);
        check(d[7:0] === data[i], $sformatf("read byte %0d = %02h, expected %02h", i, d[7:0], data[i]));
      end

      w(TX, {7'h51, 1'b0}); cmd(8'h90, nk); check(nk, "wrong address was acknowledged"); cg_i2c.sample(0, nk);
      w(CMD, 8'h40); repeat (400) @(posedge tap.clk); w(CMD, 8'h01);

      w(PRIO5, 1); w(PTH, 0); w(PIE, 32'h20); w(CTRL, 8'hC0);
      w(TX, {SADDR, 1'b0}); cmd(8'h90, nk, 1);
      r(PIP, d); check(d[5] === 1'b1, "I2C done: PLIC source 5 not pending");
      r(PCC, d); check(d === 5, $sformatf("claim returned %0d, expected 5", d));
      w(CMD, 8'h01); w(PCC, 5);
      w(TX, 8'h00); cmd(8'h50, nk);
      w(PIE, 0); w(CTRL, 8'h80);

      `uvm_info("HWSUM", $sformatf("checks=%0d fails=%0d", checks, fails), UVM_NONE)
    endtask
  endclass

  class SubsystemI2cPinTest extends MasterVIPSlaveIPBaseTest;
    `uvm_component_utils(SubsystemI2cPinTest)
    function new(string name = "SubsystemI2cPinTest", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
    endfunction
    task run_phase(uvm_phase phase);
      SubsystemI2cPinSeq q = SubsystemI2cPinSeq::type_id::create("q");
      if (!uvm_config_db#(virtual i2cpin_if)::get(this, "", "i2cpin_vif", q.v))
        `uvm_fatal("I2CPIN", "i2cpin_vif not set")
      phase.raise_objection(this);
      q.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module I2cPinHook;
  import uvm_pkg::*;
  import I2cPinPkg::*;
  i2cpin_if v();

  wire scl_mlow = !SubsystemHdlTop.dut.i2c_scl_oe_o && !SubsystemHdlTop.dut.i2c_scl_o;
  wire sda_mlow = !SubsystemHdlTop.dut.i2c_sda_oe_o && !SubsystemHdlTop.dut.i2c_sda_o;
  logic sda_slow = 1'b0;
  wire scl_bus = !scl_mlow;
  wire sda_bus = !(sda_mlow | sda_slow);

  localparam bit [6:0] SADDR = 7'h50;
  typedef enum {IDLE, ADDR, WDATA, RDATA} st_e;
  st_e st = IDLE, nxt;
  int cnt = 0;
  bit [7:0] sh, tx, ptr;
  bit wfirst, master_nack;

  always @(negedge sda_bus) if (scl_bus === 1'b1) begin st = ADDR; cnt = 0; sh = 0; end
  always @(posedge sda_bus) if (scl_bus === 1'b1) begin st = IDLE; sda_slow = 0; end

  always @(posedge scl_bus) begin
    case (st)
      ADDR, WDATA: begin if (cnt < 8) sh = {sh[6:0], sda_bus}; cnt++; end
      RDATA:       begin if (cnt == 8) master_nack = sda_bus; cnt++; end
      default: ;
    endcase
  end

  always @(negedge scl_bus) begin
    case (st)
      ADDR, WDATA: begin
        if (cnt == 8) begin
          if (st == ADDR) begin
            if (sh[7:1] == SADDR) begin sda_slow = 1; nxt = sh[0] ? RDATA : WDATA; wfirst = 1; v.addr_acks++; end
            else begin sda_slow = 0; st = IDLE; v.addr_nacks++; end
          end else begin
            sda_slow = 1;
            if (wfirst) begin ptr = sh; wfirst = 0; end
            else begin v.mem[ptr] = sh; ptr++; v.wbytes++; end
          end
        end else if (cnt == 9) begin
          sda_slow = 0; cnt = 0;
          if (st == ADDR) begin
            st = nxt;
            if (st == RDATA) begin tx = v.mem[ptr]; ptr++; sda_slow = !tx[7]; end
          end
        end
      end
      RDATA: begin
        if (cnt == 8) sda_slow = 0;
        else if (cnt == 9) begin
          cnt = 0;
          if (master_nack) begin st = IDLE; sda_slow = 0; end
          else begin tx = v.mem[ptr]; ptr++; sda_slow = !tx[7]; end
        end else if (cnt >= 1 && cnt <= 7) sda_slow = !tx[7 - cnt];
      end
      default: ;
    endcase
  end

  initial begin
    if ($test$plusargs("PIN_HOOKS")) force SubsystemHdlTop.dut.i2c_scl_i = scl_bus;
    if ($test$plusargs("PIN_HOOKS")) force SubsystemHdlTop.dut.i2c_sda_i = sda_bus;
    uvm_config_db#(virtual i2cpin_if)::set(null, "*", "i2cpin_vif", v);
  end
endmodule
