`ifndef IDIEREGSITER_DRIVER_SV
`define IDIEREGSITER_DRIVER_SV

// ============================================================
// FILE    : IdIeRegister_driver.sv
// DUT     : IdIeRegister
// PURPOSE : Drives all DUT inputs per transaction.
//           Three dispatch paths:
//             MODE_NORMAL : drives synchronous data inputs
//             MODE_FLUSH  : drives id_ie_flush=1 with data
//             MODE_RESET  : drives rst_n=0 asynchronously
//
// rst_n is driven directly (not via clocking block) to allow
// asynchronous assertion between clock edges.
// ============================================================

class IdIeRegister_driver extends uvm_driver #(IdIeRegister_seq_item);

    `uvm_component_utils(IdIeRegister_driver)

    // Virtual interface handle
    virtual IdIeRegister_if vif;

    // Transaction counter
    int unsigned drv_count;

    // ─────────────────────────────────────────────────────────
    function new(string name = "IdIeRegister_driver",
                 uvm_component parent = null);
        super.new(name, parent);
        drv_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual IdIeRegister_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("IDIE_DRV",
                "Virtual interface 'vif' not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        init_signals();
        forever begin
            seq_item_port.get_next_item(req);
            req.trans_id  = drv_count;
            req.timestamp = $time;
            drive_transaction(req);
            drv_count++;
            seq_item_port.item_done();
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // INIT_SIGNALS — safe idle state at time 0
    // ─────────────────────────────────────────────────────────
    task init_signals();
        vif.rst_n = 1'b0;                     // start in reset
        vif.drv_cb.id_ie_flush   <= 1'b0;
        vif.drv_cb.op_code_id    <= 7'h13;    // ADDI opcode (NOP-like)
        vif.drv_cb.fn_3_id       <= 3'h0;
        vif.drv_cb.result_src_id <= 3'h0;
        vif.drv_cb.mem_wr_id     <= 1'b0;
        vif.drv_cb.mem_r_id      <= 1'b0;
        vif.drv_cb.alu_ctrl_id   <= 6'h0;
        vif.drv_cb.alu_src_id    <= 1'b0;
        vif.drv_cb.reg_wr_id     <= 1'b0;
        vif.drv_cb.rd_1_id       <= 32'h0;
        vif.drv_cb.rd_2_id       <= 32'h0;
        vif.drv_cb.rd_id         <= 5'h0;
        vif.drv_cb.pc_out_id     <= 32'h0;
        vif.drv_cb.imm_ex_id     <= 32'h0;
        vif.drv_cb.pc_next_id    <= 32'h0;
        // Hold reset for 5 cycles then release
        repeat(5) @(posedge vif.clk);
        vif.rst_n = 1'b1;
        `uvm_info("IDIE_DRV", "Init done — rst_n deasserted", UVM_LOW)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_TRANSACTION — dispatch on op_mode
    // ─────────────────────────────────────────────────────────
    task drive_transaction(IdIeRegister_seq_item tx);
        case (tx.op_mode)
            MODE_NORMAL : drive_normal(tx);
            MODE_FLUSH  : drive_flush(tx);
            MODE_RESET  : drive_reset(tx);
            default: begin
                `uvm_warning("IDIE_DRV",
                    $sformatf("Unknown op_mode=%s — driving as NORMAL",
                    tx.op_mode.name()))
                drive_normal(tx);
            end
        endcase
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_NORMAL — synchronous data capture
    // ─────────────────────────────────────────────────────────
    task drive_normal(IdIeRegister_seq_item tx);
        @(vif.drv_cb);
        vif.rst_n                  = 1'b1;
        vif.drv_cb.id_ie_flush   <= 1'b0;
        vif.drv_cb.op_code_id    <= tx.op_code_id;
        vif.drv_cb.fn_3_id       <= tx.fn_3_id;
        vif.drv_cb.result_src_id <= tx.result_src_id;
        vif.drv_cb.mem_wr_id     <= tx.mem_wr_id;
        vif.drv_cb.mem_r_id      <= tx.mem_r_id;
        vif.drv_cb.alu_ctrl_id   <= tx.alu_ctrl_id;
        vif.drv_cb.alu_src_id    <= tx.alu_src_id;
        vif.drv_cb.reg_wr_id     <= tx.reg_wr_id;
        vif.drv_cb.rd_1_id       <= tx.rd_1_id;
        vif.drv_cb.rd_2_id       <= tx.rd_2_id;
        vif.drv_cb.rd_id         <= tx.rd_id;
        vif.drv_cb.pc_out_id     <= tx.pc_out_id;
        vif.drv_cb.imm_ex_id     <= tx.imm_ex_id;
        vif.drv_cb.pc_next_id    <= tx.pc_next_id;
        `uvm_info("IDIE_DRV",
            $sformatf("NORMAL tx#%0d rd_1=0x%08h rd_2=0x%08h",
            drv_count, tx.rd_1_id, tx.rd_2_id), UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_FLUSH — synchronous flush with data present
    // ─────────────────────────────────────────────────────────
    task drive_flush(IdIeRegister_seq_item tx);
        @(vif.drv_cb);
        vif.rst_n                  = 1'b1;
        vif.drv_cb.id_ie_flush   <= 1'b1;
        vif.drv_cb.op_code_id    <= tx.op_code_id;
        vif.drv_cb.fn_3_id       <= tx.fn_3_id;
        vif.drv_cb.result_src_id <= tx.result_src_id;
        vif.drv_cb.mem_wr_id     <= tx.mem_wr_id;
        vif.drv_cb.mem_r_id      <= tx.mem_r_id;
        vif.drv_cb.alu_ctrl_id   <= tx.alu_ctrl_id;
        vif.drv_cb.alu_src_id    <= tx.alu_src_id;
        vif.drv_cb.reg_wr_id     <= tx.reg_wr_id;
        vif.drv_cb.rd_1_id       <= tx.rd_1_id;
        vif.drv_cb.rd_2_id       <= tx.rd_2_id;
        vif.drv_cb.rd_id         <= tx.rd_id;
        vif.drv_cb.pc_out_id     <= tx.pc_out_id;
        vif.drv_cb.imm_ex_id     <= tx.imm_ex_id;
        vif.drv_cb.pc_next_id    <= tx.pc_next_id;
        `uvm_info("IDIE_DRV",
            $sformatf("FLUSH tx#%0d", drv_count), UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_RESET — asynchronous rst_n assertion
    //   If tx.id_ie_flush=1 also held (TC-404 simultaneous test).
    //   rst_n is deasserted at a random offset (1–4 ns) after
    //   the current posedge to model mid-cycle assertion.
    // ─────────────────────────────────────────────────────────
    task drive_reset(IdIeRegister_seq_item tx);
        int delay_ns;
        // Drive data lines stable first
        vif.drv_cb.id_ie_flush   <= tx.id_ie_flush;
        vif.drv_cb.op_code_id    <= tx.op_code_id;
        vif.drv_cb.fn_3_id       <= tx.fn_3_id;
        vif.drv_cb.result_src_id <= tx.result_src_id;
        vif.drv_cb.mem_wr_id     <= tx.mem_wr_id;
        vif.drv_cb.mem_r_id      <= tx.mem_r_id;
        vif.drv_cb.alu_ctrl_id   <= tx.alu_ctrl_id;
        vif.drv_cb.alu_src_id    <= tx.alu_src_id;
        vif.drv_cb.reg_wr_id     <= tx.reg_wr_id;
        vif.drv_cb.rd_1_id       <= tx.rd_1_id;
        vif.drv_cb.rd_2_id       <= tx.rd_2_id;
        vif.drv_cb.rd_id         <= tx.rd_id;
        vif.drv_cb.pc_out_id     <= tx.pc_out_id;
        vif.drv_cb.imm_ex_id     <= tx.imm_ex_id;
        vif.drv_cb.pc_next_id    <= tx.pc_next_id;

        // Random mid-cycle delay (1–4 ns after posedge)
        @(posedge vif.clk);
        delay_ns = $urandom_range(1, 4);
        #(delay_ns);

         // Drive data directly so monitor sees correct values with reset
        vif.rd_id      = tx.rd_id;
        vif.imm_ex_id  = tx.imm_ex_id;
        vif.rd_1_id    = tx.rd_1_id;
        vif.rd_2_id    = tx.rd_2_id;
	
	// Assert reset
        vif.rst_n = 1'b0;
        `uvm_info("IDIE_DRV",
            $sformatf("RESET tx#%0d: rst_n=0 @%0t (delay=%0dns after posedge)",
            drv_count, $time, delay_ns), UVM_MEDIUM)

        // Hold for rest of cycle + one full cycle
        @(posedge vif.clk);
        #1;
        vif.rst_n = 1'b1;
        `uvm_info("IDIE_DRV",
            $sformatf("RESET tx#%0d: rst_n=1 @%0t", drv_count, $time),
            UVM_MEDIUM)
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IDIE_DRV",
            $sformatf("Driver sent %0d transactions total", drv_count),
            UVM_LOW)
    endfunction

endclass : IdIeRegister_driver

`endif // IDIEREGSITER_DRIVER_SV
