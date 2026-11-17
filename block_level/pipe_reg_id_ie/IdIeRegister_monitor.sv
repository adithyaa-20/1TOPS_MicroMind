`ifndef IDIEREGISTER_MONITOR_SV
`define IDIEREGISTER_MONITOR_SV

class IdIeRegister_monitor extends uvm_monitor;

    `uvm_component_utils(IdIeRegister_monitor)

    virtual IdIeRegister_if.MONITOR vif;
    uvm_analysis_port #(IdIeRegister_seq_item) ap;

    function new(string name = "IdIeRegister_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual IdIeRegister_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for IdIeRegister_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            @(vif.mon_cb);
            sample();
        end
    endtask

    task sample();
        IdIeRegister_seq_item item = IdIeRegister_seq_item::type_id::create("mon_item");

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
        item.rd_id         = vif.mon_cb.rd_id;
        item.pc_out_id     = vif.mon_cb.pc_out_id;
        item.imm_ex_id     = vif.mon_cb.imm_ex_id;
        item.pc_next_id    = vif.mon_cb.pc_next_id;
        item.fw_1_id       = vif.mon_cb.fw_1_id;   // <-- new
        item.fw_2_id       = vif.mon_cb.fw_2_id;   // <-- new
        item.id_ie_flush   = vif.mon_cb.id_ie_flush;
        item.id_ie_stall   = vif.mon_cb.id_ie_stall;

        item.op_code_ie    = vif.mon_cb.op_code_ie;
        item.fn_3_ie       = vif.mon_cb.fn_3_ie;
        item.result_src_ie = vif.mon_cb.result_src_ie;
        item.mem_wr_ie     = vif.mon_cb.mem_wr_ie;
        item.mem_r_ie      = vif.mon_cb.mem_r_ie;
        item.alu_ctrl_ie   = vif.mon_cb.alu_ctrl_ie;
        item.alu_src_ie    = vif.mon_cb.alu_src_ie;
        item.reg_wr_ie     = vif.mon_cb.reg_wr_ie;
        item.rd_1_ie       = vif.mon_cb.rd_1_ie;
        item.rd_2_ie       = vif.mon_cb.rd_2_ie;
        item.rd_ie         = vif.mon_cb.rd_ie;
        item.pc_out_ie     = vif.mon_cb.pc_out_ie;
        item.imm_ex_ie     = vif.mon_cb.imm_ex_ie;
        item.pc_next_ie    = vif.mon_cb.pc_next_ie;
        item.fw_1_ie       = vif.mon_cb.fw_1_ie;   // <-- added: was missing, caused SB_MISMATCH
        item.fw_2_ie       = vif.mon_cb.fw_2_ie;   // <-- added: was missing, caused SB_MISMATCH
	item.reg_wr_commit = vif.mon_cb.reg_wr_commit;

        item.rst_n_sampled = vif.rst_n;

        `uvm_info("MON", $sformatf("Sampled: %s | ie_snapshot: op_code_ie=0x%0h rd_ie=%0d",
                  item.convert2str(), item.op_code_ie, item.rd_ie), UVM_HIGH)

        ap.write(item);
    endtask

endclass

`endif
