`ifndef SUBSYSTEMHDLTOP_INCLUDED_
`define SUBSYSTEMHDLTOP_INCLUDED_

`define AXI4LITE_MASTERWRITEINTERFACE axi4LiteMasterInterface.axi4LiteMasterWriteInterface
`define AXI4LITE_MASTERREADINTERFACE  axi4LiteMasterInterface.axi4LiteMasterReadInterface
`define AXI4LITE_MASTERINTERFACE      axi4LiteMasterInterface
`define AXI4LITE_SLAVEWRITEINTERFACE  axi4LiteSlaveInterface.axi4LiteSlaveWriteInterface
`define AXI4LITE_SLAVEREADINTERFACE   axi4LiteSlaveInterface.axi4LiteSlaveReadInterface
`define AXI4LITE_SLAVEINTERFACE       axi4LiteSlaveInterface

module SubsystemHdlTop;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import Axi4LiteWriteMasterGlobalPkg::*;
  import Axi4LiteReadMasterGlobalPkg::*;
  import Axi4LiteWriteSlaveGlobalPkg::*;
  import Axi4LiteReadSlaveGlobalPkg::*;
  import core_memory_pkg::*;

  bit clk_i;
  bit rst_ni;

  // Verification-only APB decode interface
  memmap_decode_if memmap_if(clk_i);

  // IRQ VIP observation point (interrupt side of the DUT)
  irq_if      irq_vif(clk_i);
  pin_if      pin_vif();
  logic       plic_irq_w;
  logic [3:0] plic_irq_id_w;

  initial begin
    $display("SUBSYSTEM_NOCORE_HDLTOP");
  end


  initial begin
    clk_i = 1'b0;
    forever #10 clk_i = ~clk_i;
  end

  initial begin
    rst_ni = 1'b1;
    #10 rst_ni = 1'b0;
    repeat (1) @(posedge clk_i);
    rst_ni = 1'b1;
  end

  // ── AVIP Master interface — acts as core data-bus proxy, DRIVES bus ──
  Axi4LiteMasterInterface axi4LiteMasterInterface(.aclk(clk_i),
                                                   .aresetn(rst_ni));

  // ── AVIP Slave interface — PASSIVE monitor only, taps same bus ──────
  // Drives nothing; gives the AVIP's own protocol checking + a
  // slave-side scoreboard cross-check against what actually reaches
  // the DUT boundary. See runbook: "protocol-layer correctness is
  // owned by the AVIP."
  Axi4LiteSlaveInterface axi4LiteSlaveInterface(.aclk(clk_i),
                                                 .aresetn(rst_ni));

  genvar i;
  generate
    for (i = 0; i < NO_OF_WRITEMASTERS; i++) begin : Axi4LiteMasterAgentBFM
      Axi4LiteMasterAgentBFM #(.ADDR_WIDTH(Axi4LiteWriteMasterGlobalPkg::ADDRESS_WIDTH),
                                .DATA_WIDTH(Axi4LiteWriteMasterGlobalPkg::DATA_WIDTH))
                                  axi4LiteMasterAgentBFM(`AXI4LITE_MASTERINTERFACE);
    end
    // Slave agent BFM instantiated in PASSIVE mode via env config
    // (Axi4LiteSlaveEnvConfig.isActive = UVM_PASSIVE) — set in test,
    // not here. BFM instantiation still required for monitor to exist:
    for (i = 0; i < NO_OF_WRITESLAVES; i++) begin : Axi4LiteSlaveAgentBFM
      Axi4LiteSlaveAgentBFM #(.ADDR_WIDTH(Axi4LiteWriteSlaveGlobalPkg::ADDRESS_WIDTH),
                               .DATA_WIDTH(Axi4LiteWriteSlaveGlobalPkg::DATA_WIDTH),
                               .PASSIVE_MONITOR_ONLY(1'b1))
                                 axi4LiteSlaveAgentBFM(`AXI4LITE_SLAVEINTERFACE);
    end
  endgenerate

  // ── Tap: mirror master-driven signals onto the slave monitor ────────
  // The slave interface's *inputs* (from its own monitor's perspective)
  // are tied to the same wires driving the DUT — pure fork, no drive.
  assign `AXI4LITE_SLAVEWRITEINTERFACE.awvalid = `AXI4LITE_MASTERWRITEINTERFACE.awvalid;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.awaddr  = `AXI4LITE_MASTERWRITEINTERFACE.awaddr;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.awprot  = `AXI4LITE_MASTERWRITEINTERFACE.awprot;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.wvalid  = `AXI4LITE_MASTERWRITEINTERFACE.wvalid;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.wdata   = `AXI4LITE_MASTERWRITEINTERFACE.wdata;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.wstrb   = `AXI4LITE_MASTERWRITEINTERFACE.wstrb;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.bready  = `AXI4LITE_MASTERWRITEINTERFACE.bready;

  assign `AXI4LITE_SLAVEREADINTERFACE.arvalid = `AXI4LITE_MASTERREADINTERFACE.arvalid;
  assign `AXI4LITE_SLAVEREADINTERFACE.araddr  = `AXI4LITE_MASTERREADINTERFACE.araddr;
  assign `AXI4LITE_SLAVEREADINTERFACE.arprot  = `AXI4LITE_MASTERREADINTERFACE.arprot;
  assign `AXI4LITE_SLAVEREADINTERFACE.rready  = `AXI4LITE_MASTERREADINTERFACE.rready;

  // ── Flat AVIP signals <-> DUT struct glue (verified against
  //    core_memory_pkg's AXI_LITE_TYPEDEF_ALL(axi_lite, ...) layout) ──
  axi_lite_req_t   data_req;
  axi_lite_resp_t  data_resp;

  assign data_req.aw.addr   = `AXI4LITE_MASTERWRITEINTERFACE.awaddr;
  assign data_req.aw.prot   = `AXI4LITE_MASTERWRITEINTERFACE.awprot;
  assign data_req.aw_valid  = `AXI4LITE_MASTERWRITEINTERFACE.awvalid;
  assign data_req.w.data    = `AXI4LITE_MASTERWRITEINTERFACE.wdata;
  assign data_req.w.strb    = `AXI4LITE_MASTERWRITEINTERFACE.wstrb;
  assign data_req.w_valid   = `AXI4LITE_MASTERWRITEINTERFACE.wvalid;
  assign data_req.b_ready   = `AXI4LITE_MASTERWRITEINTERFACE.bready;
  assign data_req.ar.addr   = `AXI4LITE_MASTERREADINTERFACE.araddr;
  assign data_req.ar.prot   = `AXI4LITE_MASTERREADINTERFACE.arprot;
  assign data_req.ar_valid  = `AXI4LITE_MASTERREADINTERFACE.arvalid;
  assign data_req.r_ready   = `AXI4LITE_MASTERREADINTERFACE.rready;

  assign `AXI4LITE_MASTERWRITEINTERFACE.awready = data_resp.aw_ready;
  assign `AXI4LITE_MASTERWRITEINTERFACE.wready  = data_resp.w_ready;
  assign `AXI4LITE_MASTERWRITEINTERFACE.bvalid  = data_resp.b_valid;
  assign `AXI4LITE_MASTERWRITEINTERFACE.bresp   = data_resp.b.resp;
  assign `AXI4LITE_MASTERREADINTERFACE.arready  = data_resp.ar_ready;
  assign `AXI4LITE_MASTERREADINTERFACE.rvalid   = data_resp.r_valid;
  assign `AXI4LITE_MASTERREADINTERFACE.rdata    = data_resp.r.data;
  assign `AXI4LITE_MASTERREADINTERFACE.rresp    = data_resp.r.resp;

  // DUT responses mirrored to the passive slave monitor
  assign `AXI4LITE_SLAVEWRITEINTERFACE.awready = data_resp.aw_ready;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.wready  = data_resp.w_ready;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.bvalid  = data_resp.b_valid;
  assign `AXI4LITE_SLAVEWRITEINTERFACE.bresp   = data_resp.b.resp;
  assign `AXI4LITE_SLAVEREADINTERFACE.arready  = data_resp.ar_ready;
  assign `AXI4LITE_SLAVEREADINTERFACE.rvalid   = data_resp.r_valid;
  assign `AXI4LITE_SLAVEREADINTERFACE.rdata    = data_resp.r.data;
  assign `AXI4LITE_SLAVEREADINTERFACE.rresp    = data_resp.r.resp;

  // ── Unused instruction bus — tied off per runbook Step 4 ────────────
  axi_lite_req_t  instr_req_tie;
  axi_lite_resp_t instr_resp_unused;
  assign instr_req_tie = '0;

  // ── Peripheral pin tie-offs / loopback (phases 1-5) ──────────────────
  logic         uart_rx_tie;
  logic         rtc_tick = 1'b0;
  logic [31:0]  gpio_out_w, gpio_txen_w;
  logic         spi_sdo0_w;
  always #250ns rtc_tick = ~rtc_tick;   // slow tick for CLINT MTIME
  logic [31:0]  gpio_in_tie;
  logic         spi_sdi0_tie;
  logic         i2c_scl_tie, i2c_sda_tie;
  initial uart_rx_tie = 1'b1;
  assign gpio_in_tie = pin_vif.gpio_in;
  assign pin_vif.gpio_out = gpio_out_w;
  assign spi_sdi0_tie = spi_sdo0_w;   // MOSI looped to MISO
  assign i2c_scl_tie  = 1'b1;
  assign i2c_sda_tie  = 1'b1;

  // ── DUT instantiation ──────────────────────────────────────────────
  soc_top #(.GPIO_WIDTH(32), .N_SOURCE(10)) dut (
    .clk_i             ( clk_i              ),
    .rst_ni            ( rst_ni             ),
    .test_i            ( 1'b0               ),
    .rtc_i             ( rtc_tick           ),

    .data_req_i        ( data_req           ),
    .data_resp_o       ( data_resp          ),

    .plic_irq_o        ( plic_irq_w ),
    .plic_irq_id_o     ( plic_irq_id_w ),
    .clint_timer_irq_o (                    ),
    .clint_ipi_o       (                    ),

    .uart_rx_i         ( uart_rx_tie        ),
    .uart_tx_o         (                    ),

    .gpio_in_i         ( gpio_in_tie        ),
    .gpio_out_o        ( gpio_out_w         ),
    .gpio_tx_en_o      ( gpio_txen_w        ),

    .spi_clk_o         (                    ),
    .spi_csn0_o        (                    ),
    .spi_sdo0_o        ( spi_sdo0_w         ),
    .spi_sdi0_i        ( spi_sdi0_tie       ),

    .i2c_scl_i         ( i2c_scl_tie        ),
    .i2c_scl_o         (                    ),
    .i2c_scl_oe_o      (                    ),
    .i2c_sda_i         ( i2c_sda_tie        ),
    .i2c_sda_o         (                    ),
    .i2c_sda_oe_o      (                    )
  );

  // Verification-only observation of peripheral decode.
  assign memmap_if.rst_n   = rst_ni;
  assign memmap_if.paddr   = dut.i_periph.apb_paddr;
  assign memmap_if.psel    = dut.i_periph.apb_psel;
  assign memmap_if.penable = dut.i_periph.apb_penable;
  assign memmap_if.pready  = dut.i_periph.apb_pready;
  assign memmap_if.selects = {
    dut.i_periph.sel_clint,
    dut.i_periph.sel_plic,
    dut.i_periph.sel_timer,
    dut.i_periph.sel_i2c,
    dut.i_periph.sel_spi,
    dut.i_periph.sel_gpio,
    dut.i_periph.sel_uart
  };

  // IRQ VIP signals
  assign irq_vif.rst_n    = rst_ni;
  assign irq_vif.irq      = plic_irq_w;
  assign irq_vif.irq_id   = plic_irq_id_w;
  assign irq_vif.intr_src = dut.i_periph.intr_src;
  assign irq_vif.clint_timer_irq = dut.i_periph.clint_timer_irq_o;
  assign irq_vif.clint_ipi       = dut.i_periph.clint_ipi_o;

endmodule : SubsystemHdlTop

`endif
