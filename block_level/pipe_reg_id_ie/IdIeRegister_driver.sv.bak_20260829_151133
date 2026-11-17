`ifndef IDIEREGISTER_DRIVER_SV
`define IDIEREGISTER_DRIVER_SV

class IdIeRegister_driver extends uvm_driver #(IdIeRegister_seq_item);

    `uvm_component_utils(IdIeRegister_driver)

    virtual IdIeRegister_if.DRIVER vif;

    function new(string name = "IdIeRegister_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual IdIeRegister_if.DRIVER)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for IdIeRegister_driver")
    endfunction

    task run_phase(uvm_phase phase);
        // Idle drive until reset deasserts. Reset is clock-synchronous on the
        // DUT (posedge clk or negedge rst_n) so we must not present X's on
        // the first sampled edge.
        drive_idle();
        wait (vif.rst_n === 1'b1);

        forever begin
            IdIeRegister_seq_item req;
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    task drive_idle();
        vif.drv_cb.op_code_id    <= '0;
        vif.drv_cb.fn_3_id       <= '0;
        vif.drv_cb.result_src_id <= '0;
        vif.drv_cb.mem_wr_id     <= 1'b0;
        vif.drv_cb.mem_r_id      <= 1'b0;
        vif.drv_cb.alu_ctrl_id   <= '0;
        vif.drv_cb.alu_src_id    <= 1'b0;
        vif.drv_cb.reg_wr_id     <= 1'b0;
        vif.drv_cb.rd_1_id       <= '0;
        vif.drv_cb.rd_2_id       <= '0;
        vif.drv_cb.rd_id         <= '0;
        vif.drv_cb.pc_out_id     <= '0;
        vif.drv_cb.imm_ex_id     <= '0;
        vif.drv_cb.pc_next_id    <= '0;
        vif.drv_cb.fw_1_id       <= 1'b0;   // <-- new
        vif.drv_cb.fw_2_id       <= 1'b0;   // <-- new
        vif.drv_cb.id_ie_flush   <= 1'b0;
        vif.drv_cb.id_ie_stall   <= 1'b0;
    endtask

    task drive_item(IdIeRegister_seq_item req);
        // Present the full input vector for exactly one clock; this is a
        // plain synchronous register (no handshake), so a single clocked
        // assignment per item is sufficient — no wait()/ready polling loop
        // is needed here, unlike the handshake-based blocks in this project.
        vif.drv_cb.op_code_id    <= req.op_code_id;
        vif.drv_cb.fn_3_id       <= req.fn_3_id;
        vif.drv_cb.result_src_id <= req.result_src_id;
        vif.drv_cb.mem_wr_id     <= req.mem_wr_id;
        vif.drv_cb.mem_r_id      <= req.mem_r_id;
        vif.drv_cb.alu_ctrl_id   <= req.alu_ctrl_id;
        vif.drv_cb.alu_src_id    <= req.alu_src_id;
        vif.drv_cb.reg_wr_id     <= req.reg_wr_id;
        vif.drv_cb.rd_1_id       <= req.rd_1_id;
        vif.drv_cb.rd_2_id       <= req.rd_2_id;
        vif.drv_cb.rd_id         <= req.rd_id;
        vif.drv_cb.pc_out_id     <= req.pc_out_id;
        vif.drv_cb.imm_ex_id     <= req.imm_ex_id;
        vif.drv_cb.pc_next_id    <= req.pc_next_id;
        vif.drv_cb.fw_1_id       <= req.fw_1_id;   // <-- new
        vif.drv_cb.fw_2_id       <= req.fw_2_id;   // <-- new
        vif.drv_cb.id_ie_flush   <= req.id_ie_flush;
        vif.drv_cb.id_ie_stall   <= req.id_ie_stall;
        @(vif.drv_cb);
    endtask

endclass

`endif
