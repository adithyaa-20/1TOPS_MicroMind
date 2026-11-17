//=====================================================================
// ExecuteStage_tb_top
//
// Generates clk/rst_n, instantiates the two TB interfaces, binds the
// DUT's flat port list to them, publishes the virtual interfaces to
// uvm_config_db, and kicks off run_test().
//
// CHANGE (this revision): ExecuteStage's wrapper now has a new
// top-level output, branch_taken_o. Connected it to the new
// ex_if.branch_taken_o signal (see ExecuteStage_if.sv) so Agent 1's
// monitor can sample it -- previously this port would have been left
// dangling/unconnected once the wrapper added it.
//=====================================================================
`timescale 1ns/1ps

module ExecuteStage_tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import ex_stage_pkg::*;

    // ---------------------------------------------------------------
    // Clock / reset
    // ---------------------------------------------------------------
    localparam real CLK_PERIOD_NS = 10.0; // 100 MHz

    logic clk;
    logic rst_n;

    initial clk = 1'b0;
    always #(CLK_PERIOD_NS/2.0) clk = ~clk;

    initial begin
        rst_n = 1'b0;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
    end

    // ---------------------------------------------------------------
    // TB interfaces
    // ---------------------------------------------------------------
    ExecuteStage_if #(
        .DATA_WIDTH       (ex_stage_pkg::DATA_WIDTH),
        .PC_WIDTH         (ex_stage_pkg::PC_WIDTH),
        .PC_SRC_WIDTH     (ex_stage_pkg::PC_SRC_WIDTH),
        .OPCODE_WIDTH     (ex_stage_pkg::OPCODE_WIDTH),
        .FUNCT3_WIDTH     (ex_stage_pkg::FUNCT3_WIDTH),
        .RESULT_SRC_WIDTH (ex_stage_pkg::RESULT_SRC_WIDTH),
        .ALU_CTRL_WIDTH   (ex_stage_pkg::ALU_CTRL_WIDTH)
    ) ex_if (.clk(clk), .rst_n(rst_n));

    ExecuteStage_axi_if #(
        .ADDR_WIDTH (ex_stage_pkg::PC_WIDTH),
        .DATA_WIDTH (ex_stage_pkg::DATA_WIDTH)
    ) axi_if (.clk(clk), .rst_n(rst_n));

    // ---------------------------------------------------------------
    // DUT
    // ---------------------------------------------------------------
    ExecuteStage #(
        .DATA_WIDTH   (ex_stage_pkg::DATA_WIDTH),
        .ADDR_WIDTH   (ex_stage_pkg::PC_WIDTH),
        .PC_WIDTH     (ex_stage_pkg::PC_WIDTH),
        .PC_SRC_WIDTH (ex_stage_pkg::PC_SRC_WIDTH)
    ) u_dut (
        .clk   (clk),
        .rst_n (rst_n),

        // ID/EX pipeline register inputs
        .op_code_ie        (ex_if.op_code_ie),
        .fn_3_ie           (ex_if.fn_3_ie),
        .mem_wr_ie         (ex_if.mem_wr_ie),
        .mem_r_ie          (ex_if.mem_r_ie),
        .alu_src_ie        (ex_if.alu_src_ie),
        .alu_ctrl_ie       (ex_if.alu_ctrl_ie),
        .result_src_ie     (ex_if.result_src_ie),
        .rd_1_ie           (ex_if.rd_1_ie),
        .rd_2_ie           (ex_if.rd_2_ie),
        .pc_out_ie         (ex_if.pc_out_ie),
        .imm_ex_ie         (ex_if.imm_ex_ie),
        .pc_next_ie        (ex_if.pc_next_ie),

        // From ID / Trap Handler
        .inst_decoder_mret (ex_if.inst_decoder_mret),
        .trap_taken        (ex_if.trap_taken),

        // Forwarding
        .fw_1_ie (ex_if.fw_1),
        .fw_2_ie (ex_if.fw_2),

        // CSR read data
        .csr_rdata (ex_if.csr_rdata),

        // AXI4-Lite master interface
        .d_axi_araddr  (axi_if.araddr),
        .d_axi_arvalid (axi_if.arvalid),
        .d_axi_arready (axi_if.arready),

        .d_axi_rdata   (axi_if.rdata),
        .d_axi_rresp   (axi_if.rresp),
        .d_axi_rvalid  (axi_if.rvalid),
        .d_axi_rready  (axi_if.rready),

        .d_axi_awaddr  (axi_if.awaddr),
        .d_axi_awvalid (axi_if.awvalid),
        .d_axi_awready (axi_if.awready),

        .d_axi_wdata   (axi_if.wdata),
        .d_axi_wstrb   (axi_if.wstrb),
        .d_axi_wvalid  (axi_if.wvalid),
        .d_axi_wready  (axi_if.wready),

        .d_axi_bresp   (axi_if.bresp),
        .d_axi_bvalid  (axi_if.bvalid),
        .d_axi_bready  (axi_if.bready),

        // Outputs
        .pc_src                (ex_if.pc_src),
        .pc_target_o            (ex_if.pc_target_o),
        .jalr_pc                (ex_if.jalr_pc),
        .inst_addr_misaligned   (ex_if.inst_addr_misaligned),
        .load_data              (ex_if.load_data),
        .stall_d                (ex_if.stall_d),
        .load_fault              (ex_if.load_fault),
        .store_fault             (ex_if.store_fault),
        .md_busy                (ex_if.md_busy),
        .md_req                 (ex_if.md_req),
        .branch_taken_o          (ex_if.branch_taken_o),   // NEW: wrapper's new output
        .result                  (ex_if.result),

        .bad_address             (ex_if.bad_address),
        .misalign_load           (ex_if.misalign_load),
        .misalign_store          (ex_if.misalign_store)
    );

    // ---------------------------------------------------------------
    // Publish virtual interfaces, launch UVM
    // ---------------------------------------------------------------
    initial begin
        uvm_config_db#(virtual ExecuteStage_if.DRIVER)::set(null, "uvm_test_top", "ex_drv_vif", ex_if);
        uvm_config_db#(virtual ExecuteStage_if.MONITOR)::set(null, "uvm_test_top", "ex_mon_vif", ex_if);
        uvm_config_db#(virtual ExecuteStage_axi_if.RESPONDER)::set(null, "uvm_test_top", "axi_drv_vif", axi_if);
        uvm_config_db#(virtual ExecuteStage_axi_if.MONITOR)::set(null, "uvm_test_top", "axi_mon_vif", axi_if);

        run_test();
    end

    // ---------------------------------------------------------------
    // Waveform dump (enabled via +dump plusarg, see run.sh)
    // ---------------------------------------------------------------
    initial begin
        if ($test$plusargs("dump")) begin
            $dumpfile("ExecuteStage_tb_top.vcd");
            $dumpvars(0, ExecuteStage_tb_top);
        end
    end

endmodule : ExecuteStage_tb_top
