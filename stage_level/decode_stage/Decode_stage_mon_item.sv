//==========================================================================
// decode_stage_mon_item.sv
// Transaction captured by the monitor - full snapshot of stage inputs
// AND observed outputs on the same cycle. Sent to the scoreboard for
// reference-model comparison.
//==========================================================================
class decode_stage_mon_item extends uvm_sequence_item;
    // inputs (echoed back from what was actually seen on the bus)
    bit [31:0] instr_out;
    bit [31:0] result_ex;
    bit        reg_wr_ie;
    bit        reg_wr_commit;
    bit [4:0]  rd_ie;
    // outputs
    bit        illegal_inst;
    bit        ecall;
    bit        ebreak;
    bit [11:0] csr_addr;
    bit [2:0]  funct3;
    bit [4:0]  zimm;
    bit        csr_imm_sel;
    bit        csr_enable;
    bit        mret;
    bit        use_rs1;
    bit        use_rs2;
    bit [4:0]  rd_id;
    bit [6:0]  op_code_id;
    bit [2:0]  fn_3_id;
    bit [2:0]  result_src_id;
    bit        mem_wr_id;
    bit        mem_r_id;
    bit [5:0]  alu_ctrl_id;
    bit        alu_src_id;
    bit        reg_wr_id;
    bit [31:0] rd_1_id;
    bit [31:0] rd_2_id;
    bit [31:0] imm_ex_id;
    `uvm_object_utils(decode_stage_mon_item)
    function new(string name = "decode_stage_mon_item");
        super.new(name);
    endfunction
endclass : decode_stage_mon_item
