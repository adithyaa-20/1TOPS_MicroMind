`ifndef IDIEREGISTER_IF_SV
`define IDIEREGISTER_IF_SV

interface IdIeRegister_if #(
    parameter OP_CODE_W    = 7,
    parameter FN_3_W       = 3,
    parameter RESULT_SRC_W = 3,
    parameter ALU_CTRL_W   = 6,
    parameter DATA_W       = 32,
    parameter RD_W         = 5
)(
    input wire clk,
    input wire rst_n
);

    //==========================
    // ID stage inputs (to DUT)
    //==========================
    logic [OP_CODE_W-1:0]    op_code_id;
    logic [FN_3_W-1:0]       fn_3_id;
    logic [RESULT_SRC_W-1:0] result_src_id;
    logic                    mem_wr_id;
    logic                    mem_r_id;
    logic [ALU_CTRL_W-1:0]   alu_ctrl_id;
    logic                    alu_src_id;
    logic                    reg_wr_id;
    logic [DATA_W-1:0]       rd_1_id;
    logic [DATA_W-1:0]       rd_2_id;
    logic [RD_W-1:0]         rd_id;
    logic [DATA_W-1:0]       pc_out_id;
    logic [DATA_W-1:0]       imm_ex_id;
    logic [DATA_W-1:0]       pc_next_id;
    logic                    fw_1_id;   // <-- new
    logic                    fw_2_id;   // <-- new

    //==========================
    // Control (to DUT)
    //==========================
    logic id_ie_flush;
    logic id_ie_stall;

    //==========================
    // EX stage outputs (from DUT)
    //==========================
    logic [OP_CODE_W-1:0]    op_code_ie;
    logic [FN_3_W-1:0]       fn_3_ie;
    logic [RESULT_SRC_W-1:0] result_src_ie;
    logic                    mem_wr_ie;
    logic                    mem_r_ie;
    logic [ALU_CTRL_W-1:0]   alu_ctrl_ie;
    logic                    alu_src_ie;
    logic                    reg_wr_ie;
    logic [DATA_W-1:0]       rd_1_ie;
    logic [DATA_W-1:0]       rd_2_ie;
    logic [RD_W-1:0]         rd_ie;
    logic [DATA_W-1:0]       pc_out_ie;
    logic [DATA_W-1:0]       imm_ex_ie;
    logic [DATA_W-1:0]       pc_next_ie;
    logic                    fw_1_ie;   // <-- new
    logic                    fw_2_ie;   // <-- new
    logic                    reg_wr_commit;   // <-- new

    //==========================
    // Clocking blocks
    //==========================
    clocking drv_cb @(posedge clk);
        output op_code_id, fn_3_id, result_src_id, mem_wr_id, mem_r_id,
               alu_ctrl_id, alu_src_id, reg_wr_id, rd_1_id, rd_2_id, rd_id,
               pc_out_id, imm_ex_id, pc_next_id, fw_1_id, fw_2_id,       // <-- new
               id_ie_flush, id_ie_stall;
    endclocking

    clocking mon_cb @(posedge clk);
        input op_code_id, fn_3_id, result_src_id, mem_wr_id, mem_r_id,
              alu_ctrl_id, alu_src_id, reg_wr_id, rd_1_id, rd_2_id, rd_id,
              pc_out_id, imm_ex_id, pc_next_id, fw_1_id, fw_2_id,        // <-- new
              id_ie_flush, id_ie_stall,
              op_code_ie, fn_3_ie, result_src_ie, mem_wr_ie, mem_r_ie,
              alu_ctrl_ie, alu_src_ie, reg_wr_ie, rd_1_ie, rd_2_ie, rd_ie,
              pc_out_ie, imm_ex_ie, pc_next_ie, fw_1_ie, fw_2_ie,        // <-- new
              reg_wr_commit;
    endclocking

    modport DRIVER  (clocking drv_cb, input clk, rst_n);
    modport MONITOR (clocking mon_cb, input clk, rst_n);

endinterface

`endif
