//=============================================================================
// InstructionFetchUnit_tb_top.sv
// Top-level: clock/reset generation, interface + DUT instantiation, SVA bind,
// illegal-state-force watcher, and the InstructionFetchUnit_pkg package that
// pulls in every UVM class file in dependency order.
//==========================================================================

package InstructionFetchUnit_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "InstructionFetchUnit_seq_item.sv"
  `include "InstructionFetchUnit_sequencer.sv"
  `include "InstructionFetchUnit_driver.sv"
  `include "InstructionFetchUnit_monitor.sv"
  `include "InstructionFetchUnit_coverage.sv"
  `include "InstructionFetchUnit_scoreboard.sv"
  `include "InstructionFetchUnit_agent.sv"
  `include "InstructionFetchUnit_env.sv"
  `include "InstructionFetchUnit_seq.sv"
  `include "InstructionFetchUnit_test.sv"
endpackage

`include "InstructionFetchUnit_if.sv"

module InstructionFetchUnit_tb_top;

  import uvm_pkg::*;
  import InstructionFetchUnit_pkg::*;
  `include "uvm_macros.svh"

  localparam ADDR_WIDTH  = 32;
  localparam DATA_WIDTH  = 32;
  localparam STATE_WIDTH = 2;
  localparam CLK_PERIOD  = 10; // 100 MHz

  //---------------------------------------------------------
  // Clock generation
  //---------------------------------------------------------
  bit clk;
  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  //---------------------------------------------------------
  // Interface
  //---------------------------------------------------------
  InstructionFetchUnit_if #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .STATE_WIDTH(STATE_WIDTH)
  ) vif (.clk(clk));

  //---------------------------------------------------------
  // Initial (power-on) reset - subsequent async resets during
  // TC_DIR_09 are driven by the driver via vif.pulse_async_reset()
  //---------------------------------------------------------
  initial begin
    vif.rst_n = 1'b0;
    repeat (5) @(negedge clk);
    vif.rst_n = 1'b1;
  end

  //---------------------------------------------------------
  // DUT
  //---------------------------------------------------------
  InstructionFetchUnit #(
    .ADDR_WIDTH  (ADDR_WIDTH),
    .DATA_WIDTH  (DATA_WIDTH),
    .STATE_WIDTH (STATE_WIDTH)
  ) dut (
    .clk         (clk),
    .rst_n       (vif.rst_n),

    .pc_current  (vif.pc_current),
    .flush_i     (vif.flush_i),
    .pc_freeze   (vif.pc_freeze),
    .axi_araddr  (vif.axi_araddr),
    .axi_arvalid (vif.axi_arvalid),
    .axi_arready (vif.axi_arready),

    .axi_rdata   (vif.axi_rdata),
    .axi_rresp   (vif.axi_rresp),
    .axi_rvalid  (vif.axi_rvalid),
    .axi_rready  (vif.axi_rready),

    .instr_fetch_out           (vif.instr_fetch_out),
    .pc_current_o              (vif.pc_current_o),
    .fetch_valid                (vif.fetch_valid),

    .stall_i                    (vif.stall_i),

    .instruction_access_fault   (vif.instruction_access_fault)
  );

  //---------------------------------------------------------
  // Illegal-state-force watcher (TC_DIR_10 / TC_ILL_02): tb_top owns the
  // hierarchical path to dut.state, so it performs the force/release when
  // requested by the driver over the interface handshake signal.
  //---------------------------------------------------------
  always @(posedge vif.illegal_state_req) begin
    force dut.state = 2'b11;
    @(posedge clk);
    release dut.state;
  end

  //---------------------------------------------------------
  // Coverage visibility into dut.state (see InstructionFetchUnit_if.sv)
  //---------------------------------------------------------
  assign vif.dut_state = dut.state;

  //---------------------------------------------------------
  // SVA assertion module, bound to the DUT so it can see internal state/flush_pending
  //---------------------------------------------------------
  bind InstructionFetchUnit InstructionFetchUnit_assertion #(
    .ADDR_WIDTH  (ADDR_WIDTH),
    .DATA_WIDTH  (DATA_WIDTH),
    .STATE_WIDTH (STATE_WIDTH)
  ) u_assertion (
    .clk         (clk),
    .rst_n       (rst_n),
    .pc_current  (pc_current),
    .flush_i     (flush_i),
    .axi_araddr  (axi_araddr),
    .axi_arvalid (axi_arvalid),
    .axi_arready (axi_arready),
    .axi_rdata   (axi_rdata),
    .axi_rresp   (axi_rresp),
    .axi_rvalid  (axi_rvalid),
    .axi_rready  (axi_rready),
    .instr_fetch_out          (instr_fetch_out),
    .pc_current_o             (pc_current_o),
    .fetch_valid               (fetch_valid),
    .stall_i                   (stall_i),
    .instruction_access_fault  (instruction_access_fault),
    .state                     (state),
    .flush_pending              (flush_pending),
    // Not a DUT signal -- illegal_state_req lives on the testbench
    // interface (vif), not inside the DUT, so it must be connected
    // explicitly here rather than relying on bind's implicit visibility
    // into the DUT's own internal names.
    .illegal_state_req          (vif.illegal_state_req)
  );

  //---------------------------------------------------------
  // UVM config_db virtual interface hookups + run_test()
  //---------------------------------------------------------
  initial begin
    uvm_config_db#(virtual InstructionFetchUnit_if.DRIVER)::set(null, "*", "vif", vif);
    uvm_config_db#(virtual InstructionFetchUnit_if.MONITOR)::set(null, "*", "vif", vif);
  end

  initial begin
    run_test();
  end

  //---------------------------------------------------------
  // Global watchdog: kills the sim if something truly hangs
  //---------------------------------------------------------

  initial begin
    /* VCS coverage_off */
    #50_000_000; // 50ms
    $display("FATAL: Global simulation watchdog expired at time %0t", $time);
    $finish;
    /* VCS coverage_on */
  end
  
  //---------------------------------------------------------
  // Waveform dump for Verdi
  //---------------------------------------------------------
  initial begin
    $fsdbDumpfile("InstructionFetchUnit_tb.fsdb");
    $fsdbDumpvars(0, InstructionFetchUnit_tb_top, "+all");
  end

endmodule
