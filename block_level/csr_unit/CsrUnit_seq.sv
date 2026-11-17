`include "header.vh"

// =============================================================================
// CsrUnit_seq.sv
// Agent-level sequences + virtual sequences (updated for the new CsrUnit RTL).
//
// KEY CHANGES
//  * Every test now drives >= 16 transactions (txn_count is tracked in the
//    base class and reported / checked in post_body()).
//  * Vectored mode is disabled in the RTL: mtvec tests still *request* the
//    vectored / reserved encodings (that is the stimulus), the scoreboard +
//    assertions expect them to be forced to direct mode.
//  * Counter CSRs (mcycle/mcycleh/minstret/minstreth) are part of every CSR
//    sweep, and new counter tests TC50-TC62 were added.
//  * Trap / mret are now driven as ONE-CYCLE PULSES (do_trap_pulse /
//    do_mret_pulse).  A bare do_trap()/do_mret() keeps its value on the bus
//    until the next item, which made the old TC44 trap->mret chain ineffective
//    (trap stayed asserted and always out-prioritised mret).
//  * apply_reset() first drives a clean (idle) stimulus so state left by the
//    previous vseq in the regression cannot leak into the next one.
// =============================================================================

`define VSEQ_BOILER(NAME) \
    `uvm_object_utils(NAME) \
    function new(string name = `"NAME`"); \
        super.new(name); \
    endfunction

// -----------------------------------------------------------------------
// Agent-level base sequences
// -----------------------------------------------------------------------
class decode_base_seq extends uvm_sequence #(csr_decode_seq_item);
    `uvm_object_utils(decode_base_seq)
    function new(string name = "decode_base_seq"); super.new(name); endfunction
endclass

class trap_base_seq extends uvm_sequence #(csr_trap_seq_item);
    `uvm_object_utils(trap_base_seq)
    function new(string name = "trap_base_seq"); super.new(name); endfunction
endclass

class irq_base_seq extends uvm_sequence #(csr_irq_seq_item);
    `uvm_object_utils(irq_base_seq)
    function new(string name = "irq_base_seq"); super.new(name); endfunction
endclass


// -----------------------------------------------------------------------
// Virtual sequence base
// -----------------------------------------------------------------------
class csr_vseq_base extends uvm_sequence;
    `uvm_object_utils(csr_vseq_base)

    csr_decode_sequencer p_decode;
    csr_trap_sequencer   p_trap;
    csr_irq_sequencer    p_irq;
    virtual CsrUnit_if   vif;

    // ---- transaction accounting ----------------------------------------
    int unsigned txn_count  = 0;
    int unsigned min_txns   = 16;
    bit          check_txns = 1;      // container vseqs clear this

    // ---- address tables ------------------------------------------------
    bit [11:0] csr_list [12] = '{`ADDR_MSTATUS, `ADDR_MIE, `ADDR_MTVEC, `ADDR_MSCRATCH,
                                 `ADDR_MEPC, `ADDR_MCAUSE, `ADDR_MTVAL, `ADDR_MIP,
                                 `ADDR_MCYCLE, `ADDR_MCYCLEH, `ADDR_MINSTRET, `ADDR_MINSTRETH};
    bit [11:0] ctr_list [4]  = '{`ADDR_MCYCLE, `ADDR_MCYCLEH, `ADDR_MINSTRET, `ADDR_MINSTRETH};

    function new(string name = "csr_vseq_base");
        super.new(name);
    endfunction

    virtual task post_body();
        if (check_txns) begin
            if (txn_count < min_txns)
                `uvm_warning("TXN_COUNT", $sformatf("%s drove only %0d transactions (< %0d)",
                                                    get_type_name(), txn_count, min_txns))
            else
                `uvm_info("TXN_COUNT", $sformatf("%s drove %0d transactions",
                                                 get_type_name(), txn_count), UVM_LOW)
        end
    endtask

    // ---- small random helpers ------------------------------------------
    function bit [3:0] rand_exc_code();
        bit [3:0] c [9] = '{4'd0, 4'd1, 4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7, 4'd11};
        return c[$urandom_range(0, 8)];
    endfunction

    function bit [3:0] rand_irq_code();
        bit [3:0] c [3] = '{4'd3, 4'd7, 4'd11};
        return c[$urandom_range(0, 2)];
    endfunction

    // random 12-bit address that is NOT one of the 12 implemented CSRs
    function bit [11:0] rand_unimpl_addr();
        bit [11:0] a;
        bit        hit;
        do begin
            a   = $urandom;
            hit = 0;
            foreach (csr_list[i]) if (csr_list[i] == a) hit = 1;
        end while (hit);
        return a;
    endfunction

    // ---- reset / idle ---------------------------------------------------
    // Drive one idle cycle on all 3 agents so stale stimulus is gone.
    task clean_inputs();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        csr_irq_seq_item    i_it;
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        i_it = csr_irq_seq_item::type_id::create("i_it");
        start_item(d_it, -1, p_decode);
        void'(d_it.randomize() with { csr_enable == 0; mret == 0; instret_commit == 0; });
        start_item(t_it, -1, p_trap);
        void'(t_it.randomize() with { exception_taken == 0; interrupt_taken == 0; });
        start_item(i_it, -1, p_irq);
        void'(i_it.randomize() with { irq_software == 0; irq_timer == 0; irq_external == 0; });
        finish_item(d_it, -1);
        finish_item(t_it, -1);
        finish_item(i_it, -1);
    endtask

    // clean=1 : idle the bus first (default, start of every test)
    // clean=0 : keep whatever is on the bus (reset-while-active scenarios)
    task apply_reset(int unsigned cycles = 5, bit clean = 1);
        if (clean) clean_inputs();
        @(negedge vif.clk);
        vif.rst_n <= 1'b0;
        repeat (cycles) @(negedge vif.clk);
        vif.rst_n <= 1'b1;
        @(negedge vif.clk);
        txn_count++;
    endtask

    // ---- decode-agent helpers ------------------------------------------
    // ic < 0 : leave instret_commit to its soft default distribution
    task do_write(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata, int ic = -1);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with {
            csr_addr == addr; funct3[1:0] == op; csr_enable == 1; mret == 0;
            csr_imm_sel == 1'b0; rd_1 == wdata;
            (ic >= 0) -> (instret_commit == ic[0]); })
            `uvm_error("VSEQ", "randomize failed in do_write")
        finish_item(it, -1);
        txn_count++;
    endtask

    // CSR read only (csr_enable = 0): csr_rdata shows the addressed CSR and
    // the previous write (if any) is de-asserted.
    task do_read(bit [11:0] addr, int ic = -1);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with {
            csr_addr == addr; csr_enable == 0; mret == 0;
            (ic >= 0) -> (instret_commit == ic[0]); })
            `uvm_error("VSEQ", "randomize failed in do_read")
        finish_item(it, -1);
        txn_count++;
    endtask

    task do_noop(int ic = -1);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with { csr_enable == 0; mret == 0;
                                   (ic >= 0) -> (instret_commit == ic[0]); })
            `uvm_error("VSEQ", "randomize failed in do_noop")
        finish_item(it, -1);
        txn_count++;
    endtask

    task do_mret();
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with { mret == 1; csr_enable == 0; })
            `uvm_error("VSEQ", "randomize failed in do_mret")
        finish_item(it, -1);
        txn_count++;
    endtask

    // one-cycle mret
    task do_mret_pulse();
        do_mret();
        do_noop();
    endtask

    task do_write_and_mret(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with {
            csr_addr == addr; funct3[1:0] == op; csr_enable == 1;
            mret == 1; csr_imm_sel == 1'b0; rd_1 == wdata; })
            `uvm_error("VSEQ", "randomize failed in do_write_and_mret")
        finish_item(it, -1);
        txn_count++;
    endtask

    // ---- trap-agent helpers --------------------------------------------
    task do_trap(bit exc, bit [3:0] exc_code, bit intr, bit [3:0] intr_code,
                 bit [31:0] pc, bit [31:0] mtval);
        csr_trap_seq_item it;
        it = csr_trap_seq_item::type_id::create("it");
        start_item(it, -1, p_trap);
        if (!it.randomize() with {
            exception_taken == exc; exception_code == exc_code;
            interrupt_taken == intr; interrupt_code == intr_code;
            pc_location == pc; mtval_data == mtval; })
            `uvm_error("VSEQ", "randomize failed in do_trap")
        finish_item(it, -1);
        txn_count++;
    endtask

    // decode noop + trap cleared in the SAME cycle
    task do_idle();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        start_item(d_it, -1, p_decode);
        void'(d_it.randomize() with { csr_enable == 0; mret == 0; });
        start_item(t_it, -1, p_trap);
        void'(t_it.randomize() with { exception_taken == 0; interrupt_taken == 0; });
        finish_item(d_it, -1);
        finish_item(t_it, -1);
        txn_count++;
    endtask

    // one-cycle trap
    task do_trap_pulse(bit exc, bit [3:0] exc_code, bit intr, bit [3:0] intr_code,
                       bit [31:0] pc, bit [31:0] mtval);
        do_trap(exc, exc_code, intr, intr_code, pc, mtval);
        do_idle();
    endtask

    // ---- general decode + trap in one cycle ----------------------------
    task do_decode_trap(bit [11:0] a_, bit [1:0] op_, bit [31:0] wd_, bit en_, bit mr_,
                        bit isel_, bit [4:0] zv_,
                        bit exc_, bit [3:0] ec_, bit intr_, bit [3:0] ic_,
                        bit [31:0] pc_, bit [31:0] mt_);
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        start_item(d_it, -1, p_decode);
        if (!d_it.randomize() with {
            csr_addr == a_; funct3[1:0] == op_; csr_enable == en_; mret == mr_;
            csr_imm_sel == isel_; rd_1 == wd_; zimm == zv_; })
            `uvm_error("VSEQ", "randomize failed in do_decode_trap (decode)")
        start_item(t_it, -1, p_trap);
        if (!t_it.randomize() with {
            exception_taken == exc_; exception_code == ec_;
            interrupt_taken == intr_; interrupt_code == ic_;
            pc_location == pc_; mtval_data == mt_; })
            `uvm_error("VSEQ", "randomize failed in do_decode_trap (trap)")
        finish_item(d_it, -1);
        finish_item(t_it, -1);
        txn_count++;
    endtask

    // CSR write + exception in the same cycle (trap must win)
    task do_write_and_trap(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata,
                           bit exc, bit [3:0] exc_code, bit [31:0] pc, bit [31:0] mtval);
        do_decode_trap(addr, op, wdata, 1'b1, 1'b0, 1'b0, 5'h0,
                       exc, exc_code, 1'b0, 4'h0, pc, mtval);
    endtask

    // ---- irq-agent helper ----------------------------------------------
    task do_irq(bit sw, bit tmr, bit ext);
        csr_irq_seq_item it;
        it = csr_irq_seq_item::type_id::create("it");
        start_item(it, -1, p_irq);
        if (!it.randomize() with {
            irq_software == sw; irq_timer == tmr; irq_external == ext; })
            `uvm_error("VSEQ", "randomize failed in do_irq")
        finish_item(it, -1);
        txn_count++;
    endtask

    // fully random decode + trap + irq item, one cycle
    task drive_random_triple();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        csr_irq_seq_item    i_it;
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        i_it = csr_irq_seq_item::type_id::create("i_it");
        start_item(d_it, -1, p_decode); void'(d_it.randomize());
        start_item(t_it, -1, p_trap);   void'(t_it.randomize());
        start_item(i_it, -1, p_irq);    void'(i_it.randomize());
        finish_item(d_it, -1);
        finish_item(t_it, -1);
        finish_item(i_it, -1);
        txn_count++;
    endtask

    // write a sweep of interesting values into a low/high counter pair and
    // read both halves back after every write
    task counter_write_sweep(bit [11:0] lo_addr, bit [11:0] hi_addr, int unsigned n);
        bit [31:0] vals [8] = '{32'h0, 32'h5, 32'hFFFF_FFF0, 32'hFFFF_FFFF,
                                32'h8000_0000, 32'h7FFF_FFFF, 32'h1, 32'hA5A5_A5A5};
        for (int i = 0; i < n; i++) begin
            bit [31:0] v = (i < 8) ? vals[i] : $urandom;
            do_write((i % 2) ? hi_addr : lo_addr, `CSR_OP_WRITE, v);
            do_read(lo_addr);
            do_read(hi_addr);
            do_read(lo_addr);
        end
    endtask

    task settle(int unsigned cycles = 1);
        repeat (cycles) @(posedge vif.clk);
    endtask

endclass : csr_vseq_base


// =========================================================================
// 5.1 Sanity
// =========================================================================
class vseq_tc01_sanity_reset extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc01_sanity_reset)
    task body();
        apply_reset(5);
        foreach (csr_list[i]) do_read(csr_list[i]);   // every CSR at reset value (12)
        do_irq(0, 0, 0);
        repeat (6) do_noop();
        settle(2);
    endtask
endclass


// =========================================================================
// 5.2 Directed test cases (TC02-TC21)
// =========================================================================
class vseq_tc02_mstatus_write extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc02_mstatus_write)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            // first 8: only MIE/MPIE masks; last 8: arbitrary data/ops
            // (MPP & other bits must never stick -> reads show MPP=11 only)
            bit [31:0] v  = (i == 0) ? 32'h88 : (i < 8) ? ($urandom & 32'h88) : $urandom;
            bit [1:0]  op = (i < 8) ? `CSR_OP_WRITE : $urandom_range(1, 3);
            do_write(`ADDR_MSTATUS, op, v);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

class vseq_tc03_mie_set extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc03_mie_set)
    task body();
        apply_reset(3);
        do_write(`ADDR_MIE, `CSR_OP_WRITE, 32'h080); do_read(`ADDR_MIE);
        do_write(`ADDR_MIE, `CSR_OP_SET,   32'h800); do_read(`ADDR_MIE);
        repeat (8) begin
            do_write(`ADDR_MIE, `CSR_OP_SET, 32'h1 << $urandom_range(0, 31));
            do_read(`ADDR_MIE);
        end
        settle(2);
    endtask
endclass

class vseq_tc04_mie_clear extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc04_mie_clear)
    task body();
        apply_reset(3);
        do_write(`ADDR_MIE, `CSR_OP_WRITE, 32'hFFF); do_read(`ADDR_MIE);
        do_write(`ADDR_MIE, `CSR_OP_CLEAR, 32'h888); do_read(`ADDR_MIE);
        do_write(`ADDR_MIE, `CSR_OP_WRITE, 32'hFFFF_FFFF); do_read(`ADDR_MIE);
        repeat (8) begin
            do_write(`ADDR_MIE, `CSR_OP_CLEAR, 32'h1 << $urandom_range(0, 31));
            do_read(`ADDR_MIE);
        end
        settle(2);
    endtask
endclass

class vseq_tc05_mtvec_direct extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc05_mtvec_direct)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [31:0] v = (i == 0) ? 32'h0000_1000 : ($urandom & 32'hFFFF_FFFC);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, v);
            do_read(`ADDR_MTVEC);
        end
        settle(2);
    endtask
endclass

// vectored-mode REQUESTS: RTL forces MODE to 0 (direct) -> read-back bit0 = 0
class vseq_tc06_mtvec_vectored extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc06_mtvec_vectored)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            bit [31:0] base = (i == 0) ? 32'h0000_1000 : ($urandom & 32'hFFFF_FFFC);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, base | 32'h1); do_read(`ADDR_MTVEC);
            do_write(`ADDR_MTVEC, `CSR_OP_SET,   32'h1);        do_read(`ADDR_MTVEC);
        end
        settle(2);
    endtask
endclass

class vseq_tc07_mtvec_reserved_block extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc07_mtvec_reserved_block)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            bit [31:0] base = (i == 0) ? 32'h0000_1000 : ($urandom & 32'hFFFF_FFFC);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, base | 32'h2); do_read(`ADDR_MTVEC);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, base | 32'h3); do_read(`ADDR_MTVEC);
        end
        settle(2);
    endtask
endclass

class vseq_tc08_mepc_alignment extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc08_mepc_alignment)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [31:0] v  = (i == 0) ? 32'hDEAD_BEEF : $urandom;
            bit [1:0]  op = (i < 8) ? `CSR_OP_WRITE : $urandom_range(1, 3);
            do_write(`ADDR_MEPC, op, v);
            do_read(`ADDR_MEPC);
        end
        settle(2);
    endtask
endclass

class vseq_tc09_mscratch_rw extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc09_mscratch_rw)
    task body();
        bit [31:0] pat [6] = '{32'hCAFE_BABE, 32'h0, 32'hFFFF_FFFF,
                               32'hAAAA_AAAA, 32'h5555_5555, 32'h1};
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [31:0] v  = (i < 6) ? pat[i] : $urandom;
            bit [1:0]  op = (i < 8) ? `CSR_OP_WRITE : $urandom_range(1, 3);
            do_write(`ADDR_MSCRATCH, op, v);
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

class vseq_tc10_mip_readonly extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc10_mip_readonly)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_irq($urandom_range(0, 1), $urandom_range(0, 1), $urandom_range(0, 1));
            do_write(`ADDR_MIP, `CSR_OP_WRITE, (i == 0) ? 32'hFFFF_FFFF : $urandom);
            do_read(`ADDR_MIP);
        end
        settle(2);
    endtask
endclass

class vseq_tc11_trapentry_exception extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc11_trapentry_exception)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, i[0] ? 32'h08 : 32'h88);  // MIE=1
            do_read(`ADDR_MSTATUS);
            do_trap_pulse(1, (i == 0) ? `ECALL : rand_exc_code(), 0, 4'h0,
                          (i == 0) ? 32'h1000 : $urandom, $urandom);
            do_read(`ADDR_MEPC);
            do_read(`ADDR_MCAUSE);
            do_read(`ADDR_MTVAL);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

class vseq_tc12_trapentry_interrupt extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc12_trapentry_interrupt)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, i[0] ? 32'h08 : 32'h88);
            do_read(`ADDR_MSTATUS);
            do_trap_pulse(0, 4'h0, 1, (i == 0) ? `TIMER_INTERRUPT : rand_irq_code(),
                          (i == 0) ? 32'h2000 : $urandom, $urandom);
            do_read(`ADDR_MEPC);
            do_read(`ADDR_MCAUSE);
            do_read(`ADDR_MTVAL);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

class vseq_tc13_mret extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc13_mret)
    task body();
        apply_reset(3);
        for (int i = 0; i < 6; i++) begin
            do_write(`ADDR_MEPC, `CSR_OP_WRITE, (i == 0) ? 32'h4000 : $urandom);
            do_read(`ADDR_MEPC);
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, i[0] ? 32'h80 : 32'h08);  // MPIE=1 / MIE=1
            do_read(`ADDR_MSTATUS);
            do_mret_pulse();
            do_read(`ADDR_MSTATUS);
            do_read(`ADDR_MEPC);
        end
        settle(2);
    endtask
endclass

class vseq_tc14_trappc_direct extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc14_trappc_direct)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE,
                     (i == 0) ? 32'h0000_8000 : ($urandom & 32'hFFFF_FFFC));
            do_read(`ADDR_MTVEC);
            do_trap_pulse(1, rand_exc_code(), 0, 4'h0, (i == 0) ? 32'h100 : $urandom, 32'h0);
            do_trap_pulse(0, 4'h0, 1, rand_irq_code(), $urandom, 32'h0);
        end
        settle(2);
    endtask
endclass

// vectored REQUEST + interrupts of every cause: trap_pc must stay at the base
class vseq_tc15_trappc_vectored_irq extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc15_trappc_vectored_irq)
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h0000_8001);
        do_read(`ADDR_MTVEC);
        for (int c = 0; c < 16; c++)
            do_trap_pulse(0, 4'h0, 1, c[3:0], 32'h100 + c, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc16_trappc_vectored_exception extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc16_trappc_vectored_exception)
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h0000_8001);
        do_read(`ADDR_MTVEC);
        for (int c = 0; c < 16; c++)
            do_trap_pulse(1, c[3:0], 0, 4'h0, 32'h100 + c, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc17_csr_op_noop extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc17_csr_op_noop)
    task body();
        apply_reset(3);
        repeat (20) do_noop();
        // funct3[1:0]==00 with csr_enable=1 : default case of the op mux
        foreach (csr_list[i]) do_write(csr_list[i], 2'b00, $urandom);
        do_noop();
        settle(2);
    endtask
endclass

class vseq_tc18_irq_lines_mip extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc18_irq_lines_mip)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin     // all 8 combos, twice
            do_irq(i[0], i[1], i[2]);
            do_read(`ADDR_MIP);
        end
        settle(2);
    endtask
endclass

class vseq_tc19_priority_trap_over_write extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc19_priority_trap_over_write)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [11:0] a = csr_list[i % 12];
            do_write_and_trap(a, (i == 0) ? `CSR_OP_WRITE : $urandom_range(1, 3),
                              (i == 0) ? 32'hFFFF_FFFF : $urandom,
                              1, (i == 0) ? `ILLEGAL_INSTRUCTION : rand_exc_code(),
                              (i == 0) ? 32'h3000 : $urandom, 32'h0);
            do_idle();
            do_read(a);
        end
        settle(2);
    endtask
endclass

class vseq_tc20_priority_mret_over_write extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc20_priority_mret_over_write)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [11:0] a = csr_list[i % 12];
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, $urandom & 32'h88);
            do_read(`ADDR_MSTATUS);
            do_write_and_mret(a, `CSR_OP_WRITE, (i == 0) ? 32'hFFFF_FFFF : $urandom);
            do_read(a);
        end
        settle(2);
    endtask
endclass

class vseq_tc21_priority_trap_over_mret extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc21_priority_trap_over_mret)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, $urandom & 32'h88);
            do_read(`ADDR_MSTATUS);
            // mret + trap in the same cycle: trap must win
            do_decode_trap(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h0, 1'b0, 1'b1, 1'b0, 5'h0,
                           ~i[0], (i == 0) ? `ILLEGAL_INSTRUCTION : rand_exc_code(),
                           i[0], rand_irq_code(),
                           (i == 0) ? 32'h5000 : $urandom, 32'h0);
            do_idle();
            do_read(`ADDR_MSTATUS);
            do_read(`ADDR_MEPC);
        end
        settle(2);
    endtask
endclass


// =========================================================================
// 5.3 Random test cases
// =========================================================================
class vseq_tc22_random_unconstrained extends csr_vseq_base;
    `uvm_object_utils(vseq_tc22_random_unconstrained)
    int unsigned num_txns = 5000;
    function new(string name = "vseq_tc22_random_unconstrained"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (num_txns) drive_random_triple();
    endtask
endclass

class vseq_tc23_random_unconstrained_50k extends vseq_tc22_random_unconstrained;
    `uvm_object_utils(vseq_tc23_random_unconstrained_50k)
    function new(string name = "vseq_tc23_random_unconstrained_50k");
        super.new(name);
        num_txns = 50000;
    endfunction
endclass


// =========================================================================
// 5.4 Constrained random test cases
// =========================================================================
// True round-robin over all 12 CSRs (incl. the 4 counters), random op mix
class vseq_tc24_crand_round_robin extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc24_crand_round_robin)
    task body();
        apply_reset(3);
        for (int i = 0; i < 2400; i++) begin
            csr_decode_seq_item it = csr_decode_seq_item::type_id::create("it");
            bit [11:0] pick_addr = csr_list[i % 12];
            start_item(it, -1, p_decode);
            if (!it.randomize() with {
                csr_addr == pick_addr;
                csr_enable == 1; mret == 0;
                funct3[1:0] dist { 2'b01 := 50, 2'b10 := 25, 2'b11 := 25 };
            }) `uvm_error("VSEQ", "randomize failed in tc24")
            finish_item(it, -1);
            txn_count++;
        end
    endtask
endclass

class vseq_tc25_crand_trap_heavy extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc25_crand_trap_heavy)
    task body();
        apply_reset(3);
        repeat (2000) begin
            csr_trap_seq_item it = csr_trap_seq_item::type_id::create("it");
            start_item(it, -1, p_trap);
            void'(it.randomize()); // c_trap_heavy default 40/40/20
            finish_item(it, -1);
            txn_count++;
        end
    endtask
endclass

class vseq_tc26_crand_irq_pattern extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc26_crand_irq_pattern)
    task body();
        apply_reset(3);
        repeat (2000) begin
            csr_irq_seq_item it = csr_irq_seq_item::type_id::create("it");
            start_item(it, -1, p_irq);
            void'(it.randomize());
            finish_item(it, -1);
            txn_count++;
            do_read(`ADDR_MIP);
        end
    endtask
endclass

// All four mtvec MODE encodings requested at random; RTL must force direct
class vseq_tc27_crand_mtvec_mode_toggle extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc27_crand_mtvec_mode_toggle)
    task body();
        apply_reset(3);
        repeat (500) begin
            bit [1:0] mode = $urandom_range(0, 3);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, {30'h0000_0400, mode});
            do_read(`ADDR_MTVEC);
            if ($urandom_range(0, 1))
                do_trap_pulse(0, 4'h0, 1, $urandom_range(0, 15), 32'h100, 32'h0);
            else
                do_trap_pulse(1, $urandom_range(0, 15), 0, 4'h0, 32'h100, 32'h0);
        end
    endtask
endclass

class vseq_tc28_crand_priority_storm extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc28_crand_priority_storm)
    task body();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        apply_reset(3);
        repeat (3000) begin
            d_it = csr_decode_seq_item::type_id::create("d_it");
            t_it = csr_trap_seq_item::type_id::create("t_it");
            start_item(d_it, -1, p_decode); void'(d_it.randomize());
            start_item(t_it, -1, p_trap);   void'(t_it.randomize());
            finish_item(d_it, -1);
            finish_item(t_it, -1);
            txn_count++;
            if ($urandom_range(0, 9) == 0) apply_reset(1, 0);   // reset while storm is active
        end
    endtask
endclass

class vseq_tc29_crand_mie_gate extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc29_crand_mie_gate)
    task body();
        apply_reset(3);
        repeat (1000) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, {$urandom} & 32'h88);
            do_read(`ADDR_MSTATUS);
        end
    endtask
endclass


// =========================================================================
// 5.5 Corner case test cases
// =========================================================================
class vseq_tc30_corner_reset_mid_trap extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc30_corner_reset_mid_trap)
    task body();
        for (int i = 0; i < 4; i++) begin
            apply_reset(3);
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h8); do_read(`ADDR_MSTATUS);
            do_trap(1, rand_exc_code(), 0, 4'h0, $urandom, $urandom); // held
            apply_reset(1 + i, 0);                                     // reset with trap asserted
            do_idle();
            do_read(`ADDR_MEPC);
            do_read(`ADDR_MCAUSE);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

class vseq_tc31_corner_allcsr_allones extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc31_corner_allcsr_allones)
    task body();
        apply_reset(3);
        foreach (csr_list[i]) begin
            do_write(csr_list[i], `CSR_OP_WRITE, 32'hFFFF_FFFF); do_read(csr_list[i]);
        end
        foreach (csr_list[i]) begin
            do_write(csr_list[i], `CSR_OP_CLEAR, 32'hFFFF_FFFF); do_read(csr_list[i]);
        end
        foreach (csr_list[i]) begin
            do_write(csr_list[i], `CSR_OP_SET,   32'hFFFF_FFFF); do_read(csr_list[i]);
        end
        settle(2);
    endtask
endclass

class vseq_tc32_corner_mtvec_maxbase extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc32_corner_mtvec_maxbase)
    task body();
        bit [31:0] v [4] = '{32'hFFFF_FFFC, 32'hFFFF_FFFD, 32'hFFFF_FFFE, 32'hFFFF_FFFF};
        apply_reset(3);
        foreach (v[i]) begin
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, v[i]);
            do_read(`ADDR_MTVEC);
            do_trap_pulse(1, `ECALL, 0, 4'h0, 32'h100, 32'h0);
            do_trap_pulse(0, 4'h0, 1, `TIMER_INTERRUPT, 32'h100, 32'h0);
        end
        settle(2);
    endtask
endclass

// vectored REQUEST + max interrupt cause: direct-mode target expected
class vseq_tc33_corner_mtvec_vectored_maxcause extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc33_corner_mtvec_vectored_maxcause)
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h0000_8001);
        do_read(`ADDR_MTVEC);
        for (int c = 15; c >= 0; c--) begin
            do_trap_pulse(0, 4'h0, 1, c[3:0], 32'h100 + c, 32'h0);
            do_read(`ADDR_MCAUSE);
        end
        settle(2);
    endtask
endclass

class vseq_tc34_corner_mcause_interrupt_bit extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc34_corner_mcause_interrupt_bit)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            if (i[0]) do_trap_pulse(0, 4'h0, 1, rand_irq_code(), $urandom, 32'h0);
            else      do_trap_pulse(1, rand_exc_code(), 0, 4'h0, $urandom, 32'h0);
            do_read(`ADDR_MCAUSE);
        end
        settle(2);
    endtask
endclass

class vseq_tc35_corner_mepc_zero_pc extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc35_corner_mepc_zero_pc)
    task body();
        bit [31:0] pcs [8] = '{32'h0, 32'h0, 32'h1, 32'h2, 32'h3, 32'h4,
                               32'hFFFF_FFFF, 32'hFFFF_FFFC};
        apply_reset(3);
        foreach (pcs[i]) begin
            do_trap_pulse(1, `ECALL, 0, 4'h0, pcs[i], 32'h0);
            do_read(`ADDR_MEPC);
        end
        settle(2);
    endtask
endclass

class vseq_tc36_corner_consecutive_traps extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc36_corner_consecutive_traps)
    task body();
        apply_reset(3);
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h8); do_read(`ADDR_MSTATUS);
        for (int i = 0; i < 16; i++) begin           // back-to-back, no gap
            if (i % 3 == 2)
                do_trap(0, 4'h0, 1, rand_irq_code(), $urandom, $urandom);
            else
                do_trap(1, (i % 2) ? `EBREAK : `ECALL,
                        0, 4'h0, (i == 0) ? 32'h1000 : (i == 1) ? 32'h2000 : $urandom,
                        (i == 1) ? 32'h4 : $urandom);
        end
        do_idle();
        do_read(`ADDR_MEPC); do_read(`ADDR_MCAUSE); do_read(`ADDR_MTVAL); do_read(`ADDR_MSTATUS);
        settle(2);
    endtask
endclass

class vseq_tc37_corner_mret_without_prior_trap extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc37_corner_mret_without_prior_trap)
    task body();
        for (int i = 0; i < 8; i++) begin
            apply_reset(2);                       // fresh state each time: no prior trap
            if (i[0]) begin
                do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h08);
                do_read(`ADDR_MSTATUS);
            end
            do_mret_pulse();
            do_read(`ADDR_MSTATUS);
            do_read(`ADDR_MEPC);
        end
        settle(2);
    endtask
endclass

class vseq_tc38_corner_unimplemented_csr extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc38_corner_unimplemented_csr)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [11:0] a = (i == 0) ? 12'h001 : rand_unimpl_addr();
            do_write(a, (i == 0) ? `CSR_OP_WRITE : $urandom_range(1, 3),
                     (i == 0) ? 32'hDEAD_BEEF : $urandom);
            do_read(a);                          // must read 0, nothing else disturbed
        end
        do_read(`ADDR_MSCRATCH);
        settle(2);
    endtask
endclass


// =========================================================================
// 5.6 Error / illegal input cases
// =========================================================================
class vseq_tc39_illegal_simult_excp_interrupt extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc39_illegal_simult_excp_interrupt)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_trap(1, (i == 0) ? `ILLEGAL_INSTRUCTION : rand_exc_code(),
                    1, (i == 0) ? `TIMER_INTERRUPT : rand_irq_code(),
                    (i == 0) ? 32'h1000 : $urandom, 32'h0);
            do_idle();
            do_read(`ADDR_MCAUSE);                // interrupt bit wins
        end
        settle(2);
    endtask
endclass

class vseq_tc40_illegal_funct3_default extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc40_illegal_funct3_default)
    task body();
        apply_reset(3);
        do_write(`ADDR_MSCRATCH, `CSR_OP_WRITE, 32'h1234_5678); do_read(`ADDR_MSCRATCH);
        repeat (2) begin
            foreach (csr_list[i]) begin
                do_write(csr_list[i], 2'b00, 32'hAAAA_AAAA);
                do_read(csr_list[i]);
            end
        end
        settle(2);
    endtask
endclass

class vseq_tc41_illegal_mip_write_attempt extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc41_illegal_mip_write_attempt)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_irq($urandom_range(0, 1), $urandom_range(0, 1), $urandom_range(0, 1));
            do_write(`ADDR_MIP, (i % 3) + 1,
                     (i == 0) ? 32'hFFFF_FFFF : (i == 1) ? 32'h0 : $urandom);
            do_read(`ADDR_MIP);
        end
        settle(2);
    endtask
endclass

class vseq_tc42_illegal_alloutputs_noxz extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc42_illegal_alloutputs_noxz)
    task body();
        csr_decode_seq_item d_it;
        csr_irq_seq_item    i_it;
        apply_reset(3);
        repeat (1000) begin
            d_it = csr_decode_seq_item::type_id::create("d_it");
            i_it = csr_irq_seq_item::type_id::create("i_it");
            start_item(d_it, -1, p_decode); void'(d_it.randomize());
            start_item(i_it, -1, p_irq);    void'(i_it.randomize());
            finish_item(d_it, -1);
            finish_item(i_it, -1);
            txn_count++;
        end
    endtask
endclass


// =========================================================================
// 5.7 Stress / back-to-back scenarios
// =========================================================================
class vseq_tc43_stress_rapid_csr_cycle extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc43_stress_rapid_csr_cycle)
    task body();
        bit [1:0] ops[3] = '{`CSR_OP_WRITE, `CSR_OP_SET, `CSR_OP_CLEAR};
        apply_reset(3);
        repeat (10000) begin
            int idx  = $urandom_range(0, 11);
            int oidx = $urandom_range(0, 2);
            do_write(csr_list[idx], ops[oidx], $urandom);
        end
    endtask
endclass

// FIX: trap is now a one-cycle pulse, so the following mret is effective
class vseq_tc44_stress_trap_mret_chain extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc44_stress_trap_mret_chain)
    task body();
        apply_reset(3);
        repeat (1000) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h8);           // MIE = 1
            do_trap_pulse(1, `ECALL, 0, 4'h0, $urandom, 32'h0);      // trap entry
            do_mret_pulse();                                         // restore MIE
        end
    endtask
endclass

class vseq_tc45_stress_irq_flapping extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc45_stress_irq_flapping)
    task body();
        apply_reset(3);
        repeat (5000) begin
            do_irq($urandom_range(0, 1), $urandom_range(0, 1), $urandom_range(0, 1));
            do_read(`ADDR_MIP);
        end
    endtask
endclass

class vseq_tc46_stress_max_duration extends csr_vseq_base;
    `uvm_object_utils(vseq_tc46_stress_max_duration)
    int unsigned num_cycles = 500000;
    function new(string name = "vseq_tc46_stress_max_duration"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (num_cycles) drive_random_triple();
    endtask
endclass

// TC47: toggle-coverage closure for unused csr_addr bit ranges (unimplemented
// addresses -> DUT default no-op case), back to MSTATUS after each for 1->0.
class vseq_tc47_toggle_unused_addr_bits extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc47_toggle_unused_addr_bits)
    task body();
        bit [11:0] gaps [12] = '{12'h080, 12'h038, 12'hC00, 12'h008, 12'h010, 12'h020,
                                 12'h400, 12'h800, 12'h0FF, 12'hFFF, 12'h7FF, 12'hF00};
        apply_reset(3);
        foreach (gaps[i]) begin
            do_write(gaps[i], `CSR_OP_WRITE, 32'h0);
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h0);
        end
        settle(2);
    endtask
endclass

// TC48: closes cx_addr_op / cx_mie_op noop-encoding gaps over all 12 CSRs
class vseq_tc48_noop_cross_closure extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc48_noop_cross_closure)
    task body();
        apply_reset(3);                       // also cleans stale trap/mret state
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h88);   // global_mie on
        do_read(`ADDR_MSTATUS);
        foreach (csr_list[i]) begin
            do_write(csr_list[i], 2'b00, 32'hAAAA_AAAA);
            do_read(csr_list[i]);
        end
        settle(2);
    endtask
endclass


// =========================================================================
// 5.8 Full regression (TC01-TC46)
// =========================================================================
class vseq_csr_regression extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_regression)
    function new(string name = "vseq_csr_regression");
        super.new(name);
        check_txns = 0;
    endfunction

    task run_sub(csr_vseq_base v);
        v.p_decode = p_decode;
        v.p_trap   = p_trap;
        v.p_irq    = p_irq;
        v.vif      = vif;
        v.start(null);
    endtask

    task body();
        run_sub(vseq_tc01_sanity_reset::type_id::create("v01"));
        run_sub(vseq_tc02_mstatus_write::type_id::create("v02"));
        run_sub(vseq_tc03_mie_set::type_id::create("v03"));
        run_sub(vseq_tc04_mie_clear::type_id::create("v04"));
        run_sub(vseq_tc05_mtvec_direct::type_id::create("v05"));
        run_sub(vseq_tc06_mtvec_vectored::type_id::create("v06"));
        run_sub(vseq_tc07_mtvec_reserved_block::type_id::create("v07"));
        run_sub(vseq_tc08_mepc_alignment::type_id::create("v08"));
        run_sub(vseq_tc09_mscratch_rw::type_id::create("v09"));
        run_sub(vseq_tc10_mip_readonly::type_id::create("v10"));
        run_sub(vseq_tc11_trapentry_exception::type_id::create("v11"));
        run_sub(vseq_tc12_trapentry_interrupt::type_id::create("v12"));
        run_sub(vseq_tc13_mret::type_id::create("v13"));
        run_sub(vseq_tc14_trappc_direct::type_id::create("v14"));
        run_sub(vseq_tc15_trappc_vectored_irq::type_id::create("v15"));
        run_sub(vseq_tc16_trappc_vectored_exception::type_id::create("v16"));
        run_sub(vseq_tc17_csr_op_noop::type_id::create("v17"));
        run_sub(vseq_tc18_irq_lines_mip::type_id::create("v18"));
        run_sub(vseq_tc19_priority_trap_over_write::type_id::create("v19"));
        run_sub(vseq_tc20_priority_mret_over_write::type_id::create("v20"));
        run_sub(vseq_tc21_priority_trap_over_mret::type_id::create("v21"));
        run_sub(vseq_tc22_random_unconstrained::type_id::create("v22"));
        run_sub(vseq_tc23_random_unconstrained_50k::type_id::create("v23"));
        run_sub(vseq_tc24_crand_round_robin::type_id::create("v24"));
        run_sub(vseq_tc25_crand_trap_heavy::type_id::create("v25"));
        run_sub(vseq_tc26_crand_irq_pattern::type_id::create("v26"));
        run_sub(vseq_tc27_crand_mtvec_mode_toggle::type_id::create("v27"));
        run_sub(vseq_tc28_crand_priority_storm::type_id::create("v28"));
        run_sub(vseq_tc29_crand_mie_gate::type_id::create("v29"));
        run_sub(vseq_tc30_corner_reset_mid_trap::type_id::create("v30"));
        run_sub(vseq_tc31_corner_allcsr_allones::type_id::create("v31"));
        run_sub(vseq_tc32_corner_mtvec_maxbase::type_id::create("v32"));
        run_sub(vseq_tc33_corner_mtvec_vectored_maxcause::type_id::create("v33"));
        run_sub(vseq_tc34_corner_mcause_interrupt_bit::type_id::create("v34"));
        run_sub(vseq_tc35_corner_mepc_zero_pc::type_id::create("v35"));
        run_sub(vseq_tc36_corner_consecutive_traps::type_id::create("v36"));
        run_sub(vseq_tc37_corner_mret_without_prior_trap::type_id::create("v37"));
        run_sub(vseq_tc38_corner_unimplemented_csr::type_id::create("v38"));
        run_sub(vseq_tc39_illegal_simult_excp_interrupt::type_id::create("v39"));
        run_sub(vseq_tc40_illegal_funct3_default::type_id::create("v40"));
        run_sub(vseq_tc41_illegal_mip_write_attempt::type_id::create("v41"));
        run_sub(vseq_tc42_illegal_alloutputs_noxz::type_id::create("v42"));
        run_sub(vseq_tc43_stress_rapid_csr_cycle::type_id::create("v43"));
        run_sub(vseq_tc44_stress_trap_mret_chain::type_id::create("v44"));
        run_sub(vseq_tc45_stress_irq_flapping::type_id::create("v45"));
        run_sub(vseq_tc46_stress_max_duration::type_id::create("v46"));
    endtask
endclass : vseq_csr_regression


// =========================================================================
// REV 2 -- STEP 0 mux (rd_1 / zimm / csr_imm_sel)
// =========================================================================
class csr_vseq_mux_base extends csr_vseq_base;
    `uvm_object_utils(csr_vseq_mux_base)
    function new(string name = "csr_vseq_mux_base"); super.new(name); endfunction

    task do_write_mux(bit [11:0] addr, bit [1:0] op, bit imm_sel,
                      bit [31:0] rd1_val, bit [4:0] zimm_val);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with {
            csr_addr == addr; funct3[1:0] == op; csr_enable == 1; mret == 0;
            csr_imm_sel == imm_sel; rd_1 == rd1_val; zimm == zimm_val; })
            `uvm_error("VSEQ", "randomize failed in do_write_mux")
        finish_item(it, -1);
        txn_count++;
    endtask
endclass : csr_vseq_mux_base

// TC17: imm_sel=0 -> full 32-bit rd_1 passthrough; random zimm must be ignored
class vseq_mux_tc17_imm0_write_rd1 extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc17_imm0_write_rd1)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0,
                         (i == 0) ? 32'hDEAD_BEEF : $urandom,
                         (i == 0) ? 5'h00 : $urandom_range(0, 31));
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC18: imm_sel=1, zimm max -> rd_1 ignored; rotates over all 12 CSRs
class vseq_mux_tc18_imm1_write_zimm_max extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc18_imm1_write_zimm_max)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [11:0] a = (i < 8) ? `ADDR_MSCRATCH : csr_list[i % 12];
            do_write_mux(a, `CSR_OP_WRITE, 1'b1,
                         (i == 0) ? 32'hFFFF_FFFF : $urandom, 5'h1F);
            do_read(a);
        end
        settle(2);
    endtask
endclass

// TC19: imm_sel=1, zimm=0 -> all 32 bits zero
class vseq_mux_tc19_imm1_zero_zimm extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc19_imm1_zero_zimm)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hFFFF_FFFF, 5'h00); // non-zero base
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1,
                         (i == 0) ? 32'hFFFF_FFFF : $urandom, 5'h00);
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC20: SET via zimm -> only low 5 bits may change
class vseq_mux_tc20_imm1_set_zimm extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc20_imm1_set_zimm)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0,
                         (i == 0) ? 32'hFFFF_FF00 : ($urandom & 32'hFFFF_FFE0), 5'h00);
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_SET, 1'b1, $urandom,
                         (i == 0) ? 5'h0F : $urandom_range(0, 31));
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC21: CLEAR via zimm -> upper 27 bits untouched
class vseq_mux_tc21_imm1_clear_zimm extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc21_imm1_clear_zimm)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0,
                         (i == 0) ? 32'hFFFF_FFFF : $urandom, 5'h00);
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_CLEAR, 1'b1, $urandom,
                         (i == 0) ? 5'h15 : $urandom_range(0, 31));
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC22: same 5-bit value via both paths -> identical results
class vseq_mux_tc22_imm0_vs_imm1_same_result extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc22_imm0_vs_imm1_same_result)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            bit [4:0] z = (i == 0) ? 5'h1F : $urandom_range(0, 31);
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, {27'b0, z}, 5'h00);
            do_read(`ADDR_MSCRATCH);
            do_write_mux(`ADDR_MCAUSE, `CSR_OP_WRITE, 1'b1, 32'h0, z);
            do_read(`ADDR_MCAUSE);
        end
        settle(2);
    endtask
endclass

// TC23: all 32 zimm values
class vseq_mux_tc23_imm1_all_zimm_values extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc23_imm1_all_zimm_values)
    task body();
        apply_reset(3);
        for (int z = 0; z < 32; z++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFF, z[4:0]);
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC24: alternate csr_imm_sel every cycle
class vseq_mux_tc24_toggle_between_ops extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc24_toggle_between_ops)
    task body();
        apply_reset(3);
        for (int i = 0; i < 32; i++) begin
            bit sel = i[0];
            do_write_mux((i % 4 < 2) ? `ADDR_MSCRATCH : `ADDR_MTVAL,
                         $urandom_range(1, 3), sel,
                         $urandom | 32'h1, $urandom_range(1, 31));
        end
        settle(2);
    endtask
endclass

// TC29: imm_sel=1, zimm swept twice, random rd_1 / op
class vseq_mux_tc29_crand_all_zimm extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc29_crand_all_zimm)
    task body();
        apply_reset(3);
        for (int p = 0; p < 2; p++)
            for (int z = 0; z < 32; z++)
                do_write_mux(`ADDR_MSCRATCH, $urandom_range(1, 3), 1'b1, $urandom, z[4:0]);
        settle(2);
    endtask
endclass

// TC35: zimm max + rd_1 all-ones -> upper 27 bits stay 0
class vseq_mux_tc35_corner_maxzimm_allones_rd1 extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc35_corner_maxzimm_allones_rd1)
    task body();
        apply_reset(3);
        for (int i = 0; i < 10; i++) begin
            bit [11:0] a = (i < 5) ? `ADDR_MSCRATCH : `ADDR_MTVAL;
            do_write_mux(a, (i % 3) + 1, 1'b1, 32'hFFFF_FFFF, 5'h1F);
            do_read(a);
        end
        settle(2);
    endtask
endclass

// TC36: rd_1 all-ones + zimm=0 on rd_1 path -> zimm has no effect
class vseq_mux_tc36_corner_maxrd1_zerozimm extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc36_corner_maxrd1_zerozimm)
    task body();
        apply_reset(3);
        for (int i = 0; i < 10; i++) begin
            bit [11:0] a = (i < 5) ? `ADDR_MSCRATCH : `ADDR_MTVAL;
            do_write_mux(a, (i % 3) + 1, 1'b0, 32'hFFFF_FFFF, 5'h00);
            do_read(a);
        end
        settle(2);
    endtask
endclass

// TC37: toggle csr_imm_sel while reset is being applied
class vseq_mux_tc37_corner_toggle_at_reset extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc37_corner_toggle_at_reset)
    task body();
        apply_reset(3);
        for (int i = 0; i < 4; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hAAAA_AAAA, 5'h00);
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'h0, 5'h1F);
            fork
                apply_reset(3, 0);
                begin
                    repeat (6)
                        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, $urandom_range(0, 1),
                                     $urandom, $urandom_range(0, 31));
                end
            join
            do_read(`ADDR_MSCRATCH);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

// TC38: csr_imm_sel=1 with simultaneous trap -> trap wins
class vseq_mux_tc38_corner_imm1_during_trap extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc38_corner_imm1_during_trap)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            do_decode_trap(`ADDR_MSCRATCH, `CSR_OP_WRITE, $urandom, 1'b1, 1'b0, 1'b1, 5'h1F,
                           ~i[0], (i == 0) ? `ILLEGAL_INSTRUCTION : rand_exc_code(),
                           i[0], rand_irq_code(),
                           (i == 0) ? 32'h6000 : $urandom, 32'h0);
            do_idle();
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC44: rd_1 upper bits differ from zero-extended zimm -> must be ignored
class vseq_mux_tc44_illegal_upper_rd1_ignored extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc44_illegal_upper_rd1_ignored)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1,
                         (i == 0) ? 32'hFFFF_FFFE : ($urandom | 32'h8000_0000),
                         (i == 0) ? 5'h01 : $urandom_range(0, 31));
            do_read(`ADDR_MSCRATCH);
        end
        settle(2);
    endtask
endclass

// TC49: full-speed imm_sel toggling, 5000 cycles, all 12 CSRs
class vseq_mux_tc49_stress_toggle_fullspeed extends csr_vseq_mux_base;
    `VSEQ_BOILER(vseq_mux_tc49_stress_toggle_fullspeed)
    task body();
        apply_reset(3);
        for (int i = 0; i < 5000; i++)
            do_write_mux(csr_list[$urandom_range(0, 11)], $urandom_range(1, 3),
                         i[0], $urandom, $urandom_range(0, 31));
    endtask
endclass

class vseq_csr_mux_regression extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_mux_regression)
    function new(string name = "vseq_csr_mux_regression");
        super.new(name);
        check_txns = 0;
    endfunction

    task run_sub(csr_vseq_base v);
        v.p_decode = p_decode;
        v.p_trap   = p_trap;
        v.p_irq    = p_irq;
        v.vif      = vif;
        v.start(null);
    endtask

    task body();
        run_sub(vseq_mux_tc17_imm0_write_rd1::type_id::create("m17"));
        run_sub(vseq_mux_tc18_imm1_write_zimm_max::type_id::create("m18"));
        run_sub(vseq_mux_tc19_imm1_zero_zimm::type_id::create("m19"));
        run_sub(vseq_mux_tc20_imm1_set_zimm::type_id::create("m20"));
        run_sub(vseq_mux_tc21_imm1_clear_zimm::type_id::create("m21"));
        run_sub(vseq_mux_tc22_imm0_vs_imm1_same_result::type_id::create("m22"));
        run_sub(vseq_mux_tc23_imm1_all_zimm_values::type_id::create("m23"));
        run_sub(vseq_mux_tc24_toggle_between_ops::type_id::create("m24"));
        run_sub(vseq_mux_tc29_crand_all_zimm::type_id::create("m29"));
        run_sub(vseq_mux_tc35_corner_maxzimm_allones_rd1::type_id::create("m35"));
        run_sub(vseq_mux_tc36_corner_maxrd1_zerozimm::type_id::create("m36"));
        run_sub(vseq_mux_tc37_corner_toggle_at_reset::type_id::create("m37"));
        run_sub(vseq_mux_tc38_corner_imm1_during_trap::type_id::create("m38"));
        run_sub(vseq_mux_tc44_illegal_upper_rd1_ignored::type_id::create("m44"));
        run_sub(vseq_mux_tc49_stress_toggle_fullspeed::type_id::create("m49"));
    endtask
endclass : vseq_csr_mux_regression


// =========================================================================
// REV 3 -- NEW tests for the updated RTL (counters, mstatus MPP, direct-only
// mtvec) + long multi-thousand-transaction mixed random tests
// =========================================================================

// TC50: counter reset values / early count after reset
class vseq_tc50_cnt_reset_values extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc50_cnt_reset_values)
    task body();
        apply_reset(4);
        repeat (5) foreach (ctr_list[j]) do_read(ctr_list[j]);    // 20 reads
        repeat (4) do_noop();
        settle(2);
    endtask
endclass

// TC51: mcycle free-running, consecutive reads of low and high word
class vseq_tc51_mcycle_free_run extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc51_mcycle_free_run)
    task body();
        apply_reset(3);
        repeat (20) do_read(`ADDR_MCYCLE);
        repeat (10) do_read(`ADDR_MCYCLEH);
        repeat (10) do_noop();
        settle(2);
    endtask
endclass

// TC52: minstret follows instret_commit (retire / bubble patterns)
class vseq_tc52_minstret_commit extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc52_minstret_commit)
    task body();
        apply_reset(3);
        repeat (24) do_read(`ADDR_MINSTRET, $urandom_range(0, 1));
        repeat (8)  do_read(`ADDR_MINSTRET, 1);     // back-to-back retire
        repeat (8)  do_read(`ADDR_MINSTRET, 0);     // stall: must hold
        do_read(`ADDR_MINSTRETH, 1);
        settle(2);
    endtask
endclass

// TC53: software writes to mcycle / mcycleh
class vseq_tc53_mcycle_write extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc53_mcycle_write)
    task body();
        apply_reset(3);
        counter_write_sweep(`ADDR_MCYCLE, `ADDR_MCYCLEH, 12);     // 48 txns
        settle(2);
    endtask
endclass

// TC54: software writes to minstret / minstreth
class vseq_tc54_minstret_write extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc54_minstret_write)
    task body();
        apply_reset(3);
        counter_write_sweep(`ADDR_MINSTRET, `ADDR_MINSTRETH, 12); // 48 txns
        settle(2);
    endtask
endclass

// TC55: low-word rollover carries into the high word
class vseq_tc55_cnt_rollover extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc55_cnt_rollover)
    task body();
        apply_reset(3);
        do_write(`ADDR_MCYCLE, `CSR_OP_WRITE, 32'hFFFF_FFF8);
        repeat (12) begin do_read(`ADDR_MCYCLE); do_read(`ADDR_MCYCLEH); end
        do_write(`ADDR_MINSTRET, `CSR_OP_WRITE, 32'hFFFF_FFF8, 1);
        repeat (12) begin do_read(`ADDR_MINSTRET, 1); do_read(`ADDR_MINSTRETH, 1); end
        settle(2);
    endtask
endclass

// TC56: counter CSR write blocked by trap / mret priority
class vseq_tc56_cnt_write_priority extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc56_cnt_write_priority)
    task body();
        apply_reset(3);
        for (int i = 0; i < 8; i++) begin
            bit [11:0] a = ctr_list[i % 4];
            if (i < 4) do_write_and_trap(a, `CSR_OP_WRITE, 32'h0000_1000, 1,
                                         rand_exc_code(), $urandom, 32'h0);
            else       do_write_and_mret(a, `CSR_OP_WRITE, 32'h0000_2000);
            do_idle();
            do_read(a);
            do_read(a);
        end
        do_write(`ADDR_MCYCLE, `CSR_OP_WRITE, 32'h1000);   // un-blocked write for contrast
        do_read(`ADDR_MCYCLE);
        settle(2);
    endtask
endclass

// TC57: SET / CLEAR operations on all counters
class vseq_tc57_cnt_set_clear extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc57_cnt_set_clear)
    task body();
        apply_reset(3);
        for (int i = 0; i < 12; i++) begin
            bit [11:0] a = ctr_list[i % 4];
            do_write(a, `CSR_OP_WRITE, $urandom);                        do_read(a);
            do_write(a, `CSR_OP_SET,   32'h1 << $urandom_range(0, 31));  do_read(a);
            do_write(a, `CSR_OP_CLEAR, $urandom);                        do_read(a);
        end
        settle(2);
    endtask
endclass

// TC58: counters keep counting through traps; reset clears them
class vseq_tc58_cnt_trap_reset extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc58_cnt_trap_reset)
    task body();
        apply_reset(3);
        repeat (4) begin
            repeat (3) begin
                do_trap_pulse(1, rand_exc_code(), 0, 4'h0, $urandom, $urandom);
                do_read(`ADDR_MCYCLE);
                do_read(`ADDR_MINSTRET);
            end
            apply_reset(2, 0);
            do_read(`ADDR_MCYCLE);
            do_read(`ADDR_MINSTRET);
        end
        settle(2);
    endtask
endclass

// TC59: mstatus WARL -- MPP reads 2'b11, nothing but MIE/MPIE is stored
class vseq_tc59_mstatus_mpp_warl extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc59_mstatus_mpp_warl)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            do_write(`ADDR_MSTATUS, (i % 3) + 1,
                     (i == 0) ? 32'hFFFF_FFFF : (i == 1) ? 32'h0 : $urandom);
            do_read(`ADDR_MSTATUS);
        end
        settle(2);
    endtask
endclass

// TC60: mtvec is direct-only for every low-bit pattern, every trap kind
class vseq_tc60_mtvec_direct_only extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc60_mtvec_direct_only)
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit [31:0] v = $urandom;
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, {v[31:2], i[1:0]});
            do_read(`ADDR_MTVEC);
            do_trap_pulse(1, rand_exc_code(), 0, 4'h0, $urandom, $urandom);
            do_trap_pulse(0, 4'h0, 1, rand_irq_code(), $urandom, $urandom);
        end
        settle(2);
    endtask
endclass

// TC61: 5000-cycle weighted mix of write/read/trap/mret/irq/noop
class vseq_tc61_mixed_random_5k extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc61_mixed_random_5k)
    task body();
        apply_reset(3);
        repeat (5000) begin
            int sel = $urandom_range(0, 99);
            if      (sel < 40) do_write(csr_list[$urandom_range(0, 11)], $urandom_range(1, 3), $urandom);
            else if (sel < 60) do_read(csr_list[$urandom_range(0, 11)]);
            else if (sel < 72) do_trap_pulse(1, rand_exc_code(), 0, 4'h0, $urandom, $urandom);
            else if (sel < 82) do_trap_pulse(0, 4'h0, 1, rand_irq_code(), $urandom, $urandom);
            else if (sel < 90) do_mret_pulse();
            else if (sel < 97) do_irq($urandom_range(0, 1), $urandom_range(0, 1), $urandom_range(0, 1));
            else               do_noop();
        end
    endtask
endclass

// TC62: 10000 cycles focused on counters + mstatus; traps/mret kept sparse so
// counter writes actually land
class vseq_tc62_cnt_random_10k extends csr_vseq_base;
    `VSEQ_BOILER(vseq_tc62_cnt_random_10k)
    task body();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        csr_irq_seq_item    i_it;
        apply_reset(3);
        repeat (10000) begin
            d_it = csr_decode_seq_item::type_id::create("d_it");
            t_it = csr_trap_seq_item::type_id::create("t_it");
            i_it = csr_irq_seq_item::type_id::create("i_it");
            start_item(d_it, -1, p_decode);
            void'(d_it.randomize() with {
                csr_addr inside {`ADDR_MCYCLE, `ADDR_MCYCLEH, `ADDR_MINSTRET,
                                 `ADDR_MINSTRETH, `ADDR_MSTATUS};
                csr_enable dist { 1'b1 := 70, 1'b0 := 30 };
                mret       dist { 1'b0 := 90, 1'b1 := 10 };
                funct3[1:0] dist { 2'b00 := 5, 2'b01 := 45, 2'b10 := 25, 2'b11 := 25 };
            });
            start_item(t_it, -1, p_trap);
            void'(t_it.randomize() with {
                {exception_taken, interrupt_taken} dist { 2'b00 := 85, 2'b10 := 10, 2'b01 := 5 };
            });
            start_item(i_it, -1, p_irq);
            void'(i_it.randomize());
            finish_item(d_it, -1);
            finish_item(t_it, -1);
            finish_item(i_it, -1);
            txn_count++;
        end
    endtask
endclass

// -------------------------------------------------------------------------
// Counter / new-RTL-feature regression
// -------------------------------------------------------------------------
class vseq_csr_cnt_regression extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_cnt_regression)
    function new(string name = "vseq_csr_cnt_regression");
        super.new(name);
        check_txns = 0;
    endfunction

    task run_sub(csr_vseq_base v);
        v.p_decode = p_decode;
        v.p_trap   = p_trap;
        v.p_irq    = p_irq;
        v.vif      = vif;
        v.start(null);
    endtask

    task body();
        run_sub(vseq_tc47_toggle_unused_addr_bits::type_id::create("c47"));
        run_sub(vseq_tc48_noop_cross_closure::type_id::create("c48"));
        run_sub(vseq_tc50_cnt_reset_values::type_id::create("c50"));
        run_sub(vseq_tc51_mcycle_free_run::type_id::create("c51"));
        run_sub(vseq_tc52_minstret_commit::type_id::create("c52"));
        run_sub(vseq_tc53_mcycle_write::type_id::create("c53"));
        run_sub(vseq_tc54_minstret_write::type_id::create("c54"));
        run_sub(vseq_tc55_cnt_rollover::type_id::create("c55"));
        run_sub(vseq_tc56_cnt_write_priority::type_id::create("c56"));
        run_sub(vseq_tc57_cnt_set_clear::type_id::create("c57"));
        run_sub(vseq_tc58_cnt_trap_reset::type_id::create("c58"));
        run_sub(vseq_tc59_mstatus_mpp_warl::type_id::create("c59"));
        run_sub(vseq_tc60_mtvec_direct_only::type_id::create("c60"));
        run_sub(vseq_tc61_mixed_random_5k::type_id::create("c61"));
        run_sub(vseq_tc62_cnt_random_10k::type_id::create("c62"));
    endtask
endclass : vseq_csr_cnt_regression


// -------------------------------------------------------------------------
// Rev 2 regression (original 46 + mux + TC47/48)
// -------------------------------------------------------------------------
class vseq_csr_regression_rev2 extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_regression_rev2)
    function new(string name = "vseq_csr_regression_rev2");
        super.new(name);
        check_txns = 0;
    endfunction

    task run_sub(csr_vseq_base v);
        v.p_decode = p_decode;
        v.p_trap   = p_trap;
        v.p_irq    = p_irq;
        v.vif      = vif;
        v.start(null);
    endtask

    task body();
        vseq_csr_regression                orig;
        vseq_csr_mux_regression            mux;
        vseq_tc47_toggle_unused_addr_bits  addr47;
        vseq_tc48_noop_cross_closure       noop48;
        orig   = vseq_csr_regression::type_id::create("orig");
        mux    = vseq_csr_mux_regression::type_id::create("mux");
        addr47 = vseq_tc47_toggle_unused_addr_bits::type_id::create("addr47");
        noop48 = vseq_tc48_noop_cross_closure::type_id::create("noop48");
        run_sub(orig);
        run_sub(mux);
        run_sub(addr47);
        run_sub(noop48);
    endtask
endclass : vseq_csr_regression_rev2


// -------------------------------------------------------------------------
// Rev 3 regression: everything (46 + mux + 47/48 + counter suite)
// -------------------------------------------------------------------------
class vseq_csr_regression_rev3 extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_regression_rev3)
    function new(string name = "vseq_csr_regression_rev3");
        super.new(name);
        check_txns = 0;
    endfunction

    task run_sub(csr_vseq_base v);
        v.p_decode = p_decode;
        v.p_trap   = p_trap;
        v.p_irq    = p_irq;
        v.vif      = vif;
        v.start(null);
    endtask

    task body();
        vseq_csr_regression      orig;
        vseq_csr_mux_regression  mux;
        vseq_csr_cnt_regression  cnt;
        orig = vseq_csr_regression::type_id::create("orig");
        mux  = vseq_csr_mux_regression::type_id::create("mux");
        cnt  = vseq_csr_cnt_regression::type_id::create("cnt");
        run_sub(orig);
        run_sub(mux);
        run_sub(cnt);
    endtask
endclass : vseq_csr_regression_rev3
