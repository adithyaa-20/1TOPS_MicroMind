//=====================================================================
// ExecuteStage_monitor -- Agent 1 monitor, Agent 2 passive monitor,
// and the ex_axi_cycle_txn class it publishes.
//
// CHANGE (this revision): ex_monitor::run_phase now also captures
// vif.mon_cb.branch_taken_o into t.branch_taken_o, mirroring how every
// other ExecuteStage output is captured. See ExecuteStage_if.sv for
// the new signal and ExecuteStage_seq_item.sv for the new ex_out_txn
// field it's written into.
//=====================================================================
class ex_monitor extends uvm_monitor;

    `uvm_component_utils(ex_monitor)

    virtual ExecuteStage_if.MONITOR vif;

    uvm_analysis_port #(ex_out_txn) ap;

    longint unsigned cycle_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual ExecuteStage_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal("EX_MON", "virtual interface ExecuteStage_if.MONITOR not set")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            @(vif.mon_cb);
            if (vif.rst_n === 1'b1) begin
                ex_out_txn t = ex_out_txn::type_id::create("t");
                t.op_code_ie        = vif.mon_cb.op_code_ie;
                t.fn_3_ie           = vif.mon_cb.fn_3_ie;
                t.mem_wr_ie         = vif.mon_cb.mem_wr_ie;
                t.mem_r_ie          = vif.mon_cb.mem_r_ie;
                t.alu_src_ie        = vif.mon_cb.alu_src_ie;
                t.alu_ctrl_ie       = vif.mon_cb.alu_ctrl_ie;
                t.result_src_ie     = vif.mon_cb.result_src_ie;
                t.rd_1_ie           = vif.mon_cb.rd_1_ie;
                t.rd_2_ie           = vif.mon_cb.rd_2_ie;
                t.pc_out_ie         = vif.mon_cb.pc_out_ie;
                t.imm_ex_ie         = vif.mon_cb.imm_ex_ie;
                t.pc_next_ie        = vif.mon_cb.pc_next_ie;
                t.inst_decoder_mret = vif.mon_cb.inst_decoder_mret;
                t.trap_taken        = vif.mon_cb.trap_taken;
                t.fw_1              = vif.mon_cb.fw_1;
                t.fw_2              = vif.mon_cb.fw_2;
                t.csr_rdata         = vif.mon_cb.csr_rdata;

                t.pc_src                = vif.mon_cb.pc_src;
                t.pc_target_o           = vif.mon_cb.pc_target_o;
                t.jalr_pc               = vif.mon_cb.jalr_pc;
                t.inst_addr_misaligned  = vif.mon_cb.inst_addr_misaligned;
                t.load_data             = vif.mon_cb.load_data;
                t.stall_d               = vif.mon_cb.stall_d;
                t.load_fault            = vif.mon_cb.load_fault;
                t.store_fault           = vif.mon_cb.store_fault;
                t.md_busy               = vif.mon_cb.md_busy;
                t.md_req                = vif.mon_cb.md_req;           // NEW
                t.branch_taken_o        = vif.mon_cb.branch_taken_o;   // NEW
                t.result                = vif.mon_cb.result;
                t.bad_address           = vif.mon_cb.bad_address;
                t.misalign_load         = vif.mon_cb.misalign_load;
                t.misalign_store        = vif.mon_cb.misalign_store;

                t.cycle_num = cycle_count++;
                ap.write(t);
            end
        end
    endtask

endclass : ex_monitor
class ex_axi_cycle_txn extends uvm_sequence_item;
    bit axi_busy;   // an AR..R or AW/W..B sequence is currently outstanding
    bit ar_fire, r_fire, aw_fire, w_fire, b_fire;
    `uvm_object_utils(ex_axi_cycle_txn)
    function new(string name = "ex_axi_cycle_txn");
        super.new(name);
    endfunction
endclass : ex_axi_cycle_txn
//=====================================================================
// ex_axi_monitor -- Agent 2 passive monitor. Observes the full
// AXI4-Lite handshake independently of the responder driver
// (Section 3.1: axi_lite_monitor).
//=====================================================================
class ex_axi_monitor extends uvm_monitor;

    `uvm_component_utils(ex_axi_monitor)

    virtual ExecuteStage_axi_if.MONITOR vif;
    uvm_analysis_port #(ex_axi_cycle_txn) ap;

    bit busy;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual ExecuteStage_axi_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal("EX_AXI_MON", "virtual interface ExecuteStage_axi_if.MONITOR not set")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            ex_axi_cycle_txn t;
            @(vif.mon_cb);
            if (vif.rst_n !== 1'b1) continue;

            t = ex_axi_cycle_txn::type_id::create("t");
            t.ar_fire = vif.mon_cb.arvalid && vif.mon_cb.arready;
            t.r_fire  = vif.mon_cb.rvalid  && vif.mon_cb.rready;
            t.aw_fire = vif.mon_cb.awvalid && vif.mon_cb.awready;
            t.w_fire  = vif.mon_cb.wvalid  && vif.mon_cb.wready;
            t.b_fire  = vif.mon_cb.bvalid  && vif.mon_cb.bready;

            if (t.ar_fire || t.aw_fire) busy = 1'b1;
            if (t.r_fire  || t.b_fire)  busy = 1'b0;

            t.axi_busy = busy || vif.mon_cb.arvalid || vif.mon_cb.awvalid || vif.mon_cb.wvalid;
            ap.write(t);
        end
    endtask

endclass : ex_axi_monitor
