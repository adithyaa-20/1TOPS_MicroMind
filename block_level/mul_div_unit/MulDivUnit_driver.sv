`ifndef MULDIVUNIT_DRIVER_SV
`define MULDIVUNIT_DRIVER_SV

class MulDivUnit_driver extends uvm_driver #(MulDivUnit_seq_item);
    `uvm_component_utils(MulDivUnit_driver)

    virtual MulDivUnit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual MulDivUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRIVER", "No virtual interface found in config_db")
    endfunction

    function logic [5:0] pick_md_op(int unsigned i);
        case (i % 8)
            0: return `ALU_MUL;
            1: return `ALU_DIV;
            2: return `ALU_MULH;
            3: return `ALU_REM;
            4: return `ALU_MULU;
            5: return `ALU_DIVU;
            6: return `ALU_MULSU;
            default: return `ALU_REMU;
        endcase
    endfunction

    task init_signals();
        vif.driver_cb.rst_n    <= 1'b0;
        vif.driver_cb.alu_ctrl <= '0;
        vif.driver_cb.rd_1     <= '0;
        vif.driver_cb.rd_2     <= '0;
        @(vif.driver_cb);
        @(vif.driver_cb);
        vif.driver_cb.rst_n    <= 1'b1;
        @(vif.driver_cb);
    endtask

    task run_phase(uvm_phase phase);
        MulDivUnit_seq_item item;
        init_signals();
        forever begin
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    task drive_item(MulDivUnit_seq_item item);
        int timeout;

        // ── OPTIONAL LEADING GAP (NEW) ────────────────────────────
        repeat (item.gap_cycles) @(vif.driver_cb);

        // ── RESET ITEM ────────────────────────────────────────────
        if (item.rst_n == 1'b0) begin
            vif.driver_cb.rst_n    <= 1'b0;
            vif.driver_cb.alu_ctrl <= '0;
            vif.driver_cb.rd_1     <= '0;
            vif.driver_cb.rd_2     <= '0;
            @(vif.driver_cb);
            vif.driver_cb.rst_n    <= 1'b1;
            @(vif.driver_cb);
            return;
        end

        // ── WAIT FOR DUT TO BE FREE ───────────────────────────────
        timeout = 0;
        while (vif.driver_cb.md_busy === 1'b1) begin
            @(vif.driver_cb);
            if (timeout++ > 64)
                `uvm_fatal("DRIVER", "md_busy pre-issue timeout")
        end

        // ── DRIVE INPUTS ──────────────────────────────────────────
        @(vif.driver_cb);
        vif.driver_cb.rst_n    <= 1'b1;
        vif.driver_cb.alu_ctrl <= item.alu_ctrl;
        vif.driver_cb.rd_1     <= item.rd_1;
        vif.driver_cb.rd_2     <= item.rd_2;

        // ── WAIT ONE CLOCK: this is the DUT load edge ─────────────
        @(vif.driver_cb);

        // ── RESET DURING THE OP (NEW) ─────────────────────────────
        // rst_at_cycle = N asserts reset on the Nth busy cycle after
        // the load edge. 1 hits a shortcut's single busy cycle;
        // 2..33 sweep a full 32-iteration op; >=34 lands after
        // completion.
        if (item.rst_at_cycle > 0) begin
            repeat (item.rst_at_cycle - 1) @(vif.driver_cb);
            vif.driver_cb.rst_n    <= 1'b0;
            vif.driver_cb.alu_ctrl <= '0;
            vif.driver_cb.rd_1     <= '0;
            vif.driver_cb.rd_2     <= '0;
            @(vif.driver_cb);
            vif.driver_cb.rst_n    <= 1'b1;
            @(vif.driver_cb);
            return;
        end

        // ── SCRAMBLE LIVE INPUTS (NEW) ────────────────────────────
        // DUT must ignore these: op_issued blocks reload and the
        // result path uses alu_ctrl_reg / latched operands.
        if (item.scramble_cycles > 0) begin
            for (int unsigned s = 0; s < item.scramble_cycles; s++) begin
                vif.driver_cb.alu_ctrl <= pick_md_op(s + item.alu_ctrl + 1);
                vif.driver_cb.rd_1     <= $urandom;
                vif.driver_cb.rd_2     <= $urandom;
                @(vif.driver_cb);
            end
        end

        // ── OPTIONAL HOLD ─────────────────────────────────────────
        // Hold alu_ctrl/rd_1/rd_2 across the entire busy window and
        // one cycle past it (instruction parked in EX).
        if (item.hold_req) begin
            int hold_timeout;
            hold_timeout = 0;
            while (vif.driver_cb.md_busy !== 1'b1) begin
                @(vif.driver_cb);
                if (hold_timeout++ > 8)
                    `uvm_fatal("DRIVER", "hold_req: md_busy never asserted after load")
            end
            while (vif.driver_cb.md_busy === 1'b1) begin
                @(vif.driver_cb);
                if (hold_timeout++ > 64)
                    `uvm_fatal("DRIVER", "hold_req: md_busy stuck high -- possible reload/livelock with alu_ctrl held")
            end
            @(vif.driver_cb); // one extra cycle held past the completion edge
        end

        // ── DE-ASSERT INPUTS ──────────────────────────────────────
        vif.driver_cb.alu_ctrl <= '0;
        vif.driver_cb.rd_1     <= '0;
        vif.driver_cb.rd_2     <= '0;
        @(vif.driver_cb);
        @(vif.driver_cb);   // idle cycle for A04

    endtask

endclass
`endif
