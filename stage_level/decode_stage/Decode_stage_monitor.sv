//==========================================================================
// decode_stage_monitor.sv
//==========================================================================
class decode_stage_monitor extends uvm_monitor;
    `uvm_component_utils(decode_stage_monitor)
    virtual decode_stage_if.MONITOR vif;
    uvm_analysis_port #(decode_stage_mon_item) ap;
    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual decode_stage_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "virtual interface (decode_stage_if.MONITOR) not set")
    endfunction
    task run_phase(uvm_phase phase);
        decode_stage_mon_item item;
        wait (vif.rst_n === 1'b1);
        forever begin
            @(vif.mon_cb);
            item = decode_stage_mon_item::type_id::create("item");
            item.instr_out     = vif.mon_cb.instr_out;
            item.result_ex     = vif.mon_cb.result_ex;
            item.reg_wr_ie     = vif.mon_cb.reg_wr_ie;
            item.reg_wr_commit = vif.mon_cb.reg_wr_commit;
            item.rd_ie         = vif.mon_cb.rd_ie;
            item.illegal_inst  = vif.mon_cb.illegal_inst;
            item.ecall         = vif.mon_cb.ecall;
            item.ebreak        = vif.mon_cb.ebreak;
            item.csr_addr      = vif.mon_cb.csr_addr;
            item.funct3        = vif.mon_cb.funct3;
            item.zimm          = vif.mon_cb.zimm;
            item.csr_imm_sel   = vif.mon_cb.csr_imm_sel;
            item.csr_enable    = vif.mon_cb.csr_enable;
            item.mret          = vif.mon_cb.mret;
            item.use_rs1       = vif.mon_cb.use_rs1;
            item.use_rs2       = vif.mon_cb.use_rs2;
            item.rd_id         = vif.mon_cb.rd_id;
            item.op_code_id    = vif.mon_cb.op_code_id;
            item.fn_3_id       = vif.mon_cb.fn_3_id;
            item.result_src_id = vif.mon_cb.result_src_id;
            item.mem_wr_id     = vif.mon_cb.mem_wr_id;
            item.mem_r_id      = vif.mon_cb.mem_r_id;
            item.alu_ctrl_id   = vif.mon_cb.alu_ctrl_id;
            item.alu_src_id    = vif.mon_cb.alu_src_id;
            item.reg_wr_id     = vif.mon_cb.reg_wr_id;
            item.rd_1_id       = vif.mon_cb.rd_1_id;
            item.rd_2_id       = vif.mon_cb.rd_2_id;
            item.imm_ex_id     = vif.mon_cb.imm_ex_id;
            ap.write(item);
        end
    endtask
endclass : decode_stage_monitor
