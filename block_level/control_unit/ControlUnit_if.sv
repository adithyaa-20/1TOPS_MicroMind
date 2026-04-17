`ifndef CU_IF_SV
`define CU_IF_SV

// ============================================================
// FILE    : cu_if.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : SystemVerilog interface for the ControlUnit DUT.
//           Wraps all DUT inputs and outputs into a single
//           interface object. Clocking blocks ensure proper
//           setup/hold margins between TB and DUT.
//
// NOTE    : ControlUnit is purely combinational — no clock/reset
//           inside the DUT. The clock here is a TB convenience
//           clock so driver and monitor can synchronise on edges.
// ============================================================

interface cu_if (input logic clk);

    // ─────────────────────────────────────────────────────────
    // DUT INPUTS  (driven by driver)
    // ─────────────────────────────────────────────────────────
    logic [6:0]  op_code;   // opcode field [6:0]
    logic [2:0]  fn_3;      // funct3 field [2:0]
    logic [6:0]  fn_7;      // funct7 field [6:0]

    // ─────────────────────────────────────────────────────────
    // DUT OUTPUTS  (sampled by monitor)
    // ─────────────────────────────────────────────────────────
    logic [6:0]  op_code_id;   // passthrough opcode
    logic [2:0]  fn_3_id;      // passthrough funct3
    logic [2:0]  result_src;   // result mux select [2:0]
    logic        mem_wr;       // memory write enable
    logic        mem_r;        // memory read enable
    logic [5:0]  alu_ctrl;     // ALU operation [5:0]
    logic        alu_src;      // 0=RS2 1=immediate
    logic        reg_wr;       // register file write enable
    logic        use_rs1;      // instruction reads RS1
    logic        use_rs2;      // instruction reads RS2
    logic [2:0]  imm_src;      // immediate encoding select [2:0]

    // ─────────────────────────────────────────────────────────
    // DRIVER CLOCKING BLOCK
    // Inputs driven 1ns BEFORE the rising edge (setup time)
    // ─────────────────────────────────────────────────────────
    clocking drv_cb @(posedge clk);
        default input  #1 output #1;
        output op_code;
        output fn_3;
        output fn_7;
    endclocking

    // ─────────────────────────────────────────────────────────
    // MONITOR CLOCKING BLOCK
    // Outputs sampled 1ns AFTER the rising edge (hold time)
    // ─────────────────────────────────────────────────────────
    clocking mon_cb @(posedge clk);
        default input  #1 output #1;
        input  op_code;
        input  fn_3;
        input  fn_7;
        input  op_code_id;
        input  fn_3_id;
        input  result_src;
        input  mem_wr;
        input  mem_r;
        input  alu_ctrl;
        input  alu_src;
        input  reg_wr;
        input  use_rs1;
        input  use_rs2;
        input  imm_src;
    endclocking

    // ─────────────────────────────────────────────────────────
    // MODPORT — restricts access per role
    // ─────────────────────────────────────────────────────────
    modport driver_mp  (clocking drv_cb, input clk);
    modport monitor_mp (clocking mon_cb, input clk);
    modport dut_mp (
        input  op_code, fn_3, fn_7,
        output op_code_id, fn_3_id, result_src,
               mem_wr, mem_r, alu_ctrl, alu_src,
               reg_wr, use_rs1, use_rs2, imm_src
    );

endinterface : cu_if

`endif // CU_IF_SV
