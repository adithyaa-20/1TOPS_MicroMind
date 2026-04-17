
`ifndef IDIEREGSITER_IF_SV
`define IDIEREGSITER_IF_SV

// ============================================================
// FILE    : IdIeRegister_if.sv
// DUT     : IdIeRegister
// PURPOSE : SystemVerilog interface — all DUT ports
//           Driver clocking block  : drv_cb  (synchronous inputs)
//           Monitor clocking block : mon_cb  (inputs + outputs)
//           rst_n is driven directly (asynchronous, outside CB)
// ============================================================

interface IdIeRegister_if (input logic clk);

    // ── DUT input ports ──────────────────────────────────────
    logic [6:0]  op_code_id;
    logic [2:0]  fn_3_id;
    logic [2:0]  result_src_id;
    logic        mem_wr_id;
    logic        mem_r_id;
    logic [5:0]  alu_ctrl_id;
    logic        alu_src_id;
    logic        reg_wr_id;
    logic [31:0] rd_1_id;
    logic [31:0] rd_2_id;
    logic [4:0]  rd_id;
    logic [31:0] pc_out_id;
    logic [31:0] imm_ex_id;
    logic [31:0] pc_next_id;
    logic        rst_n;         // driven async — outside clocking block
    logic        id_ie_flush;

    // ── DUT output ports ─────────────────────────────────────
    logic [6:0]  op_code_ie;
    logic [2:0]  fn_3_ie;
    logic [2:0]  result_src_ie;
    logic        mem_wr_ie;
    logic        mem_r_ie;
    logic [5:0]  alu_ctrl_ie;
    logic        alu_src_ie;
    logic        reg_wr_ie;
    logic [31:0] rd_1_ie;
    logic [31:0] rd_2_ie;
    logic [4:0]  rd_ie;
    logic [31:0] pc_out_ie;
    logic [31:0] imm_ex_ie;
    logic [31:0] pc_next_ie;

    // ── Driver clocking block ────────────────────────────────
    // Setup 1 ns before posedge; outputs applied 1 ns after posedge
    clocking drv_cb @(posedge clk);
        default input #1 output #1;
        output op_code_id;
        output fn_3_id;
        output result_src_id;
        output mem_wr_id;
        output mem_r_id;
        output alu_ctrl_id;
        output alu_src_id;
        output reg_wr_id;
        output rd_1_id;
        output rd_2_id;
        output rd_id;
        output pc_out_id;
        output imm_ex_id;
        output pc_next_id;
        output id_ie_flush;
        // rst_n NOT in drv_cb — driven directly for async behaviour
    endclocking

    // ── Monitor clocking block ───────────────────────────────
    // Samples 1 ns after posedge (outputs settled)
    clocking mon_cb @(posedge clk);
        default input #1;
        input op_code_id;
        input fn_3_id;
        input result_src_id;
        input mem_wr_id;
        input mem_r_id;
        input alu_ctrl_id;
        input alu_src_id;
        input reg_wr_id;
        input rd_1_id;
        input rd_2_id;
        input rd_id;
        input pc_out_id;
        input imm_ex_id;
        input pc_next_id;
        input id_ie_flush;
        input op_code_ie;
        input fn_3_ie;
        input result_src_ie;
        input mem_wr_ie;
        input mem_r_ie;
        input alu_ctrl_ie;
        input alu_src_ie;
        input reg_wr_ie;
        input rd_1_ie;
        input rd_2_ie;
        input rd_ie;
        input pc_out_ie;
        input imm_ex_ie;
        input pc_next_ie;
    endclocking

    // ── Modports ─────────────────────────────────────────────
    modport DRV_MP (clocking drv_cb, output rst_n, input clk);
    modport MON_MP (clocking mon_cb, input  rst_n, input clk);

endinterface : IdIeRegister_if

`endif // IDIEREGSITER_IF_SV
