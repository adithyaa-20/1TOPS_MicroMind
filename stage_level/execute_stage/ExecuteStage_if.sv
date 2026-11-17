//=====================================================================
// ExecuteStage_if
//
// Contains BOTH DUT-facing interfaces used by this testbench:
//   - ExecuteStage_if      : Agent 1 (ID/EX pipeline register +
//                             control/forwarding/CSR + non-AXI outputs)
//   - ExecuteStage_axi_if  : Agent 2 (AXI4-Lite master port of
//                             ExecuteStage; TB is the responder/slave)
// Kept in one file to match the requested 1-file-per-role layout;
// see Test Plan Section 2.2 for why two interfaces/agents are needed.
//
// CHANGE (this revision): ExecuteStage's wrapper now exposes a new
// top-level output, branch_taken_o (assign branch_taken_o =
// branch_taken;), driven straight out of AluUnit's branch comparator.
// The interface previously had no signal to carry it and mon_cb never
// sampled it, so nothing downstream (ex_out_txn / ex_monitor /
// ex_scoreboard) could see or check it even though ex_ref_model's
// predict() was already computing the correct value internally and
// silently discarding it. Added branch_taken_o as a plain DUT output,
// sampled through mon_cb exactly like every other ExecuteStage output
// (result, pc_src, bad_address, etc.). Not added to drv_cb -- Agent 1
// never drives this signal, it's DUT-generated only.
//=====================================================================

interface ExecuteStage_if #(
    parameter DATA_WIDTH       = 32,
    parameter PC_WIDTH         = 32,
    parameter PC_SRC_WIDTH     = `PC_SRC_WIDTH,
    parameter OPCODE_WIDTH     = 7,
    parameter FUNCT3_WIDTH     = 3,
    parameter RESULT_SRC_WIDTH = 3,
    parameter ALU_CTRL_WIDTH   = 6
) (
    input logic clk,
    input logic rst_n
);

    //-------------------------------------------------------------
    // Primary inputs (driven by Agent 1)
    //-------------------------------------------------------------
    logic [OPCODE_WIDTH-1:0]     op_code_ie;
    logic [FUNCT3_WIDTH-1:0]     fn_3_ie;
    logic                        mem_wr_ie;
    logic                        mem_r_ie;
    logic                        alu_src_ie;
    logic [ALU_CTRL_WIDTH-1:0]   alu_ctrl_ie;
    logic [RESULT_SRC_WIDTH-1:0] result_src_ie;
    logic [DATA_WIDTH-1:0]       rd_1_ie;
    logic [DATA_WIDTH-1:0]       rd_2_ie;
    logic [PC_WIDTH-1:0]         pc_out_ie;
    logic [DATA_WIDTH-1:0]       imm_ex_ie;
    logic [PC_WIDTH-1:0]         pc_next_ie;
    logic                        inst_decoder_mret;
    logic                        trap_taken;
    logic                        fw_1;
    logic                        fw_2;
    logic [DATA_WIDTH-1:0]       csr_rdata;

    //-------------------------------------------------------------
    // Primary outputs (sampled by Agent 1 monitor / output monitor)
    //-------------------------------------------------------------
    logic [PC_SRC_WIDTH-1:0]     pc_src;
    logic [PC_WIDTH-1:0]         pc_target_o;
    logic [PC_WIDTH-1:0]         jalr_pc;
    logic                        inst_addr_misaligned;
    logic [DATA_WIDTH-1:0]       load_data;
    logic                        stall_d;
    logic                        load_fault;
    logic                        store_fault;
    logic                        md_busy;
    // ExecuteStage's updated RTL bubbles up MulDivUnit's md_req
    // as a new top-level output. Added alongside md_busy so Agent 1
    // can sample it every cycle like every other DUT output.
    logic                        md_req;
    // NEW: ExecuteStage's updated wrapper also bubbles up AluUnit's
    // branch_taken comparator result as branch_taken_o. Added for the
    // same reason as md_req above -- see header note.
    logic                        branch_taken_o;
    logic [DATA_WIDTH-1:0]       result;
    logic [DATA_WIDTH-1:0]       bad_address;
    logic                        misalign_load;
    logic                        misalign_store;

    //-------------------------------------------------------------
    // Driver clocking block: drives inputs a small skew after the
    // active clock edge so they are stable well before the next edge.
    //
    // FIX (prior revision): stall_d is sampled here (as an input)
    // rather than being read as a raw, unsynchronized wire off the
    // DRIVER modport. Previously the driver's stall-hold loop tested
    // `vif.stall_d` directly, which is not guaranteed to be sampled at
    // the same #1step point the monitor's mon_cb uses for the same
    // signal on the same edge. That skew between the driver's raw read
    // and the monitor's clocking-block sample could -- on the exact
    // edge stall_d transitions -- cause the driver to believe a cycle
    // is still "held" (or already released) one edge out of step with
    // what the monitor published in ex_out_txn. That, in turn, could
    // desync the scoreboard's expected_rd_cnt/expected_wr_cnt tracking
    // relative to real AXI completions (seen as a run of "Unexpected
    // AXI READ completion" scoreboard errors starting from a single
    // missed/duplicated mem_r_ie/mem_wr_ie push). Routing stall_d
    // through drv_cb guarantees the driver and monitor agree on its
    // value on every edge.
    //
    // FIX (prior revision): md_busy is now sampled here too, for the
    // same reason and by the same mechanism as stall_d above.
    // stage_level testing has no HazardUnit instantiated (it is a
    // global/riscv_top block, not present at this level), so nothing
    // was reproducing HazardUnit's `stall_d || md_busy -> id_ie_stall`
    // gating on the driver side. The driver's run_phase hold loop now
    // checks `vif.drv_cb.md_busy` alongside `vif.drv_cb.stall_d`; that
    // requires md_busy to be a drv_cb input, same as stall_d, rather
    // than an unsynchronized raw modport read.
    //
    // branch_taken_o is NOT added here -- it is a pure DUT output the
    // driver never needs to react to (unlike stall_d/md_busy, which
    // gate the driver's hold loop), so it only needs to be visible to
    // mon_cb below.
    //-------------------------------------------------------------
    clocking drv_cb @(posedge clk);
        default input #1step output #2;
        input  stall_d, md_busy;
        output op_code_ie, fn_3_ie, mem_wr_ie, mem_r_ie, alu_src_ie,
               alu_ctrl_ie, result_src_ie, rd_1_ie, rd_2_ie, pc_out_ie,
               imm_ex_ie, pc_next_ie, inst_decoder_mret, trap_taken,
               fw_1, fw_2, csr_rdata;
    endclocking

    //-------------------------------------------------------------
    // Monitor clocking block: samples both inputs and outputs on the
    // same edge Agent 1's driver applies stimulus, per Section 3.3.
    //-------------------------------------------------------------
    clocking mon_cb @(posedge clk);
        default input #1step output #1step;
        input op_code_ie, fn_3_ie, mem_wr_ie, mem_r_ie, alu_src_ie,
              alu_ctrl_ie, result_src_ie, rd_1_ie, rd_2_ie, pc_out_ie,
              imm_ex_ie, pc_next_ie, inst_decoder_mret, trap_taken,
              fw_1, fw_2, csr_rdata,
              pc_src, pc_target_o, jalr_pc, inst_addr_misaligned,
              load_data, stall_d, load_fault, store_fault, md_busy,
              md_req,           // ExecuteStage's md_req output
              branch_taken_o,   // NEW: ExecuteStage's branch_taken_o output
              result, bad_address, misalign_load, misalign_store;
    endclocking

    // stall_d and md_busy are sampled through drv_cb (see FIX notes
    // above), so neither is listed as a separate raw modport input here.
    modport DRIVER  (clocking drv_cb, input clk, input rst_n);
    modport MONITOR (clocking mon_cb, input clk, input rst_n);

    //-------------------------------------------------------------
    // A7: result / pc_src never X/Z after reset (Section 6)
    //-------------------------------------------------------------
    property p_no_x_result;
        @(posedge clk) disable iff (!rst_n) !$isunknown(result);
    endproperty
    a_no_x_result: assert property (p_no_x_result)
        else $error("[ExecuteStage_if] result went to X/Z with rst_n high");

    property p_no_x_pc_src;
        @(posedge clk) disable iff (!rst_n) !$isunknown(pc_src);
    endproperty
    a_no_x_pc_src: assert property (p_no_x_pc_src)
        else $error("[ExecuteStage_if] pc_src went to X/Z with rst_n high");

    //-------------------------------------------------------------
    // A8: jalr_pc[0] always 0 (LsbClear invariant)
    //-------------------------------------------------------------
    property p_jalr_lsb_clear;
        @(posedge clk) disable iff (!rst_n) jalr_pc[0] == 1'b0;
    endproperty
    a_jalr_lsb_clear: assert property (p_jalr_lsb_clear)
        else $error("[ExecuteStage_if] jalr_pc[0] not cleared");

    //-------------------------------------------------------------
    // A5: md_result (via result when result_src selects MD) does not
    // change while md_busy is asserted mid-operation. The stronger
    // data-stability check is done against the reference model in the
    // scoreboard.
    //
    // NOTE (Section 5.6 review, TC-STR-03 failure triage):
    // A previous version of this file also asserted that md_busy could
    // not fall and then immediately re-assert on the very next
    // operation (p_md_busy_no_glitch / a_md_busy_no_glitch). That
    // property was removed:
    //   - MUL_DIV_UNIT.docx (external port list + RTL flowchart) places
    //     no minimum-gap / cooldown requirement on md_busy; it is
    //     documented simply as "busy in multi-cycle operation."
    //   - md_busy is a registered output driven from a single
    //     synchronous always_ff-style block in MulDivUnit.v (posedge
    //     clk / negedge rst_n only), so it cannot glitch combinationally
    //     -- it can only take the value assigned to it on a clock edge.
    //     A same-edge 1->0->(reload)->1 sequence across two consecutive
    //     operations is therefore legal RTL behavior, not a hazard.
    //   - ex_stress_muldiv_saturation_seq (TC-STR-03) intentionally
    //     issues a new MUL/DIV op the cycle md_busy deasserts, to
    //     exercise back-to-back multi-cycle throughput; the old
    //     property flagged that correct, intended behavior as an error.
    // If a true minimum-gap requirement is added to the microarchitecture
    // spec in the future, re-introduce a property here that checks it
    // explicitly (e.g. gated on a documented cooldown count) rather than
    // treating any immediate reload as a glitch.
    //-------------------------------------------------------------

endinterface : ExecuteStage_if



interface ExecuteStage_axi_if #(
    parameter ADDR_WIDTH     = 32,
    parameter DATA_WIDTH     = 32,
    parameter AXI_RESP_WIDTH = 2,
    parameter WSTRB_WIDTH    = DATA_WIDTH/8
) (
    input logic clk,
    input logic rst_n
);

    // ---- AR (DUT drives addr/valid, TB drives ready) ----
    logic [ADDR_WIDTH-1:0]     araddr;
    logic                      arvalid;
    logic                      arready;

    // ---- R (TB drives data/resp/valid, DUT drives ready) ----
    logic [DATA_WIDTH-1:0]     rdata;
    logic [AXI_RESP_WIDTH-1:0] rresp;
    logic                      rvalid;
    logic                      rready;

    // ---- AW (DUT drives addr/valid, TB drives ready) ----
    logic [ADDR_WIDTH-1:0]     awaddr;
    logic                      awvalid;
    logic                      awready;

    // ---- W (DUT drives data/strb/valid, TB drives ready) ----
    logic [DATA_WIDTH-1:0]     wdata;
    logic [WSTRB_WIDTH-1:0]    wstrb;
    logic                      wvalid;
    logic                      wready;

    // ---- B (TB drives resp/valid, DUT drives ready) ----
    logic [AXI_RESP_WIDTH-1:0] bresp;
    logic                      bvalid;
    logic                      bready;

    //-------------------------------------------------------------
    // Responder (TB-as-slave) driver clocking block
    //-------------------------------------------------------------
    clocking rsp_cb @(posedge clk);
        default input #1step output #2;
        input  araddr, arvalid, awaddr, awvalid, wdata, wstrb, wvalid, rready, bready;
        output arready, rdata, rresp, rvalid, awready, wready, bresp, bvalid;
    endclocking

    //-------------------------------------------------------------
    // Passive monitor clocking block
    //-------------------------------------------------------------
    clocking mon_cb @(posedge clk);
        default input #1step output #1step;
        input araddr, arvalid, arready, rdata, rresp, rvalid, rready,
              awaddr, awvalid, awready, wdata, wstrb, wvalid, wready,
              bresp, bvalid, bready;
    endclocking

    modport RESPONDER (clocking rsp_cb, input clk, input rst_n);
    modport MONITOR    (clocking mon_cb, input clk, input rst_n);

    //-------------------------------------------------------------
    // A2: ARVALID/ARADDR stable until ARREADY sampled high
    //-------------------------------------------------------------
    property p_ar_stable;
        @(posedge clk) disable iff (!rst_n)
            (arvalid && !arready) |=> (arvalid && $stable(araddr));
    endproperty
    a_ar_stable: assert property (p_ar_stable)
        else $error("[ExecuteStage_axi_if] ARVALID/ARADDR not stable until ARREADY");

    //-------------------------------------------------------------
    // A3: AWVALID/AWADDR and WVALID/WDATA/WSTRB stable until ready
    //-------------------------------------------------------------
    property p_aw_stable;
        @(posedge clk) disable iff (!rst_n)
            (awvalid && !awready) |=> (awvalid && $stable(awaddr));
    endproperty
    a_aw_stable: assert property (p_aw_stable)
        else $error("[ExecuteStage_axi_if] AWVALID/AWADDR not stable until AWREADY");

    property p_w_stable;
        @(posedge clk) disable iff (!rst_n)
            (wvalid && !wready) |=> (wvalid && $stable(wdata) && $stable(wstrb));
    endproperty
    a_w_stable: assert property (p_w_stable)
        else $error("[ExecuteStage_axi_if] WVALID/WDATA/WSTRB not stable until WREADY");

    //-------------------------------------------------------------
    // A4: BREADY asserted within a bounded number of cycles of BVALID
    //-------------------------------------------------------------
    property p_bready_bound;
        @(posedge clk) disable iff (!rst_n)
            bvalid |-> ##[0:16] bready;
    endproperty
    a_bready_bound: assert property (p_bready_bound)
        else $error("[ExecuteStage_axi_if] BREADY not asserted within bound after BVALID");

    //-------------------------------------------------------------
    // A10: never a read and write outstanding simultaneously
    // (single-outstanding-transaction design of DataBus_AXI4Lite)
    //-------------------------------------------------------------
    logic r_outstanding, w_outstanding;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_outstanding <= 1'b0;
            w_outstanding <= 1'b0;
        end else begin
            if (arvalid && arready) r_outstanding <= 1'b1;
            if (rvalid && rready)   r_outstanding <= 1'b0;
            if (awvalid && awready) w_outstanding <= 1'b1;
            if (bvalid && bready)   w_outstanding <= 1'b0;
        end
    end

    property p_one_hot_outstanding;
        @(posedge clk) disable iff (!rst_n) !(r_outstanding && w_outstanding);
    endproperty
    a_one_hot_outstanding: assert property (p_one_hot_outstanding)
        else $error("[ExecuteStage_axi_if] simultaneous read+write transactions outstanding");

endinterface : ExecuteStage_axi_if
