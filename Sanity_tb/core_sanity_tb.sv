// ============================================================
// core_sanity_tb.sv
// RV32IM Core Sanity Testbench
// Reset   : Active-low asynchronous (rst_n)
// Memory  : AXI-Lite behavioral models
// ============================================================
`timescale 1ns/1ps

module core_sanity_tb;

    // ── Parameters ────────────────────────────────────────────
    parameter RESET_PC      = 32'h0000_0000;
    parameter IMEM_BASE     = 32'h0001_0000;
    parameter DMEM_BASE     = 32'h0002_0000;
    parameter CLK_PERIOD    = 10;
    parameter TIMEOUT_LIMIT = 100_000;

    // ── Clock and reset ───────────────────────────────────────
    logic clk   = 0;
    logic rst_n = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // ── Interrupt lines ───────────────────────────────────────
    logic irq_external = 0;
    logic irq_timer    = 0;
    logic irq_software = 0;

    // ── AXI-Lite: Instruction bus ─────────────────────────────
    logic        i_arvalid, i_arready;
    logic [31:0] i_araddr;
    logic        i_rvalid,  i_rready;
    logic [31:0] i_rdata;
    logic [1:0]  i_rresp;

    // ── AXI-Lite: Data bus ────────────────────────────────────
    logic        d_awvalid, d_awready;
    logic [31:0] d_awaddr;
    logic        d_wvalid,  d_wready;
    logic [31:0] d_wdata;
    logic [3:0]  d_wstrb;
    logic        d_bvalid,  d_bready;
    logic [1:0]  d_bresp;
    logic        d_arvalid, d_arready;
    logic [31:0] d_araddr;
    logic        d_rvalid,  d_rready;
    logic [31:0] d_rdata;
    logic [1:0]  d_rresp;

    // ── Writeback observation ─────────────────────────────────
    // UPDATE these names when RTL is available
    logic        wb_reg_wr  = 0;
    logic [4:0]  wb_rd      = 0;
    logic [31:0] wb_result  = 0;
    logic [31:0] wb_pc      = 0;

    // ── Test counters ─────────────────────────────────────────
    integer total_pass = 0;
    integer total_fail = 0;
    string  current_test = "NONE";

    // ── Memory model instantiations ───────────────────────────
    imem_model #(
        .MEM_DEPTH (8192),
        .BASE_ADDR (IMEM_BASE)
    ) u_imem (
        .clk      (clk),
        .rst_n    (rst_n),
        .s_arvalid(i_arvalid), .s_arready(i_arready),
        .s_araddr (i_araddr),
        .s_rvalid (i_rvalid),  .s_rready (i_rready),
        .s_rdata  (i_rdata),   .s_rresp  (i_rresp)
    );

    dmem_model #(
        .MEM_DEPTH (8192),
        .BASE_ADDR (DMEM_BASE)
    ) u_dmem (
        .clk      (clk),
        .rst_n    (rst_n),
        .s_awvalid(d_awvalid), .s_awready(d_awready),
        .s_awaddr (d_awaddr),
        .s_wvalid (d_wvalid),  .s_wready (d_wready),
        .s_wdata  (d_wdata),   .s_wstrb  (d_wstrb),
        .s_bvalid (d_bvalid),  .s_bready (d_bready),
        .s_bresp  (d_bresp),
        .s_arvalid(d_arvalid), .s_arready(d_arready),
        .s_araddr (d_araddr),
        .s_rvalid (d_rvalid),  .s_rready (d_rready),
        .s_rdata  (d_rdata),   .s_rresp  (d_rresp)
    );

    // ── DUT — uncomment when RTL is available ─────────────────
    /*
    riscv_core u_core (
        .clk          (clk),
        .rst_n        (rst_n),
        .i_arvalid    (i_arvalid), .i_arready(i_arready),
        .i_araddr     (i_araddr),
        .i_rvalid     (i_rvalid),  .i_rready (i_rready),
        .i_rdata      (i_rdata),   .i_rresp  (i_rresp),
        .d_awvalid    (d_awvalid), .d_awready(d_awready),
        .d_awaddr     (d_awaddr),
        .d_wvalid     (d_wvalid),  .d_wready (d_wready),
        .d_wdata      (d_wdata),   .d_wstrb  (d_wstrb),
        .d_bvalid     (d_bvalid),  .d_bready (d_bready),
        .d_bresp      (d_bresp),
        .d_arvalid    (d_arvalid), .d_arready(d_arready),
        .d_araddr     (d_araddr),
        .d_rvalid     (d_rvalid),  .d_rready (d_rready),
        .d_rdata      (d_rdata),   .d_rresp  (d_rresp),
        .irq_external (irq_external),
        .irq_timer    (irq_timer),
        .irq_software (irq_software),
        .o_reg_wr     (wb_reg_wr),
        .o_rd         (wb_rd),
        .o_result     (wb_result),
        .o_pc         (wb_pc)
    );
    */

    // ── Utility tasks ─────────────────────────────────────────
    task apply_reset();
        rst_n = 0;
        repeat(8) @(posedge clk);
        @(negedge clk);
        rst_n = 1;
        repeat(3) @(posedge clk);
        $display("[RESET] Released. Core fetching from PC=0x%08h", RESET_PC);
    endtask

    task clear_imem();
        for (int i = 0; i < 256; i++)
            u_imem.mem[i] = 32'h00000013;
    endtask

    task clear_dmem();
        for (int i = 0; i < 256; i++)
            u_dmem.mem[i] = 32'h0;
    endtask

    // ── Waveform dump ─────────────────────────────────────────
    initial begin
        $dumpfile("core_sanity_tb.vcd");
        $dumpvars(0, core_sanity_tb);
    end

    // ── Timeout watchdog ──────────────────────────────────────
    initial begin
        #(TIMEOUT_LIMIT * CLK_PERIOD);
        $display("\n[WATCHDOG] TIMEOUT after %0d cycles! Test: %s",
                  TIMEOUT_LIMIT, current_test);
        $finish;
    end

    // ── Main test sequence ────────────────────────────────────
    initial begin
        $display("==============================================");
        $display("  RV32IM CORE SANITY TESTBENCH");
        $display("  Reset PC : 0x%08h", RESET_PC);
        $display("  IMEM base: 0x%08h", IMEM_BASE);
        $display("  DMEM base: 0x%08h", DMEM_BASE);
        $display("==============================================\n");

        apply_reset();

        current_test = "ARITHMETIC";
        $display("\n[GROUP 1] Arithmetic Tests");
        clear_imem(); clear_dmem();
        run_test_arithmetic();

        current_test = "BRANCHES";
        $display("\n[GROUP 2] Branch Tests");
        clear_imem(); clear_dmem();
        run_test_branches();

        current_test = "JUMPS";
        $display("\n[GROUP 3] Jump Tests");
        clear_imem(); clear_dmem();
        run_test_jumps();

        current_test = "LOAD_STORE";
        $display("\n[GROUP 4] Load/Store Tests");
        clear_imem(); clear_dmem();
        run_test_load_store();

        current_test = "M_EXTENSION";
        $display("\n[GROUP 5] M-Extension Tests");
        clear_imem(); clear_dmem();
        run_test_m_extension();

        current_test = "DATA_HAZARDS";
        $display("\n[GROUP 6] Data Hazard Tests");
        clear_imem(); clear_dmem();
        run_test_data_hazards();

        current_test = "CONTROL_HAZARDS";
        $display("\n[GROUP 7] Control Hazard Tests");
        clear_imem(); clear_dmem();
        run_test_control_hazards();

        current_test = "STRUCTURAL_HAZARDS";
        $display("\n[GROUP 8] Structural Hazard Tests");
        clear_imem(); clear_dmem();
        run_test_structural_hazards();

        current_test = "INTERRUPTS";
        $display("\n[GROUP 9] Interrupt Tests");
        clear_imem(); clear_dmem();
        run_test_interrupts();

        $display("\n==============================================");
        $display("  SANITY TB COMPLETE");
        $display("  PASS : %0d", total_pass);
        $display("  FAIL : %0d", total_fail);
        $display("  TOTAL: %0d", total_pass + total_fail);
        if (total_fail == 0)
            $display("  RESULT: ALL TESTS PASSED");
        else
            $display("  RESULT: %0d TEST(S) FAILED", total_fail);
        $display("==============================================\n");
        $finish;
    end

    // ── Test tasks included inside module scope ───────────────
    `include "test_arithmetic.sv"
    `include "test_branches.sv"
    `include "test_jumps.sv"
    `include "test_load_store.sv"
    `include "test_m_extension.sv"

endmodule
