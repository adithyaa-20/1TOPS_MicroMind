`include "header.vh"

// =============================================================================
// CsrUnit_seq.sv
// Per-agent item sequences + virtual sequences implementing the test plan
// (Section 5, TC01-TC46). Virtual sequences drive all three sequencers
// (and rst_n directly through the virtual interface) to reproduce the
// exact stimulus described in the plan.
// =============================================================================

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
// Virtual sequence base — holds handles to all 3 sequencers and the vif
// (needed to drive rst_n directly and to check TC-specific settle time).
// Provides reusable helper tasks so each TC-specific sequence stays thin
// and traceable back to the test-plan row it implements.
// -----------------------------------------------------------------------
class csr_vseq_base extends uvm_sequence;
    `uvm_object_utils(csr_vseq_base)

    csr_decode_sequencer p_decode;
    csr_trap_sequencer   p_trap;
    csr_irq_sequencer    p_irq;
    virtual CsrUnit_if    vif;

    function new(string name = "csr_vseq_base");
        super.new(name);
    endfunction

    // ---- helpers -------------------------------------------------------

    task apply_reset(int unsigned cycles = 5);
    // Synchronize BOTH edges of rst_n to negedge clk (matching drv_cb's
    // timing) and use non-blocking assignment so this never lands in the
    // same timestep as mon_cb's #1step posedge sample. The old code
    // asserted rst_n immediately -- unsynchronized to any clock edge --
    // with a blocking assignment, which could race with mon_cb's sample
    // when apply_reset() was called right after a prior sub-vseq's
    // settle() ended on a posedge (exactly the TC01->TC02-style
    // sub-vseq boundaries where act=0x00000000 mismatches showed up).
    	@(negedge vif.clk);
    	vif.rst_n <= 1'b0;
    	repeat (cycles) @(negedge vif.clk);
    	vif.rst_n <= 1'b1;
    	@(negedge vif.clk);
    endtask





    // NOTE: csr_imm_sel and zimm are now `rand` fields on
    // csr_decode_seq_item (with a `soft` default of 0), so any randomize()
    // call that doesn't explicitly constrain them will fall back to 0/0.
    // The three helpers below (do_write, do_write_and_mret,
    // do_write_and_trap) are used by the original 46 TCs, none of which
    // care about the imm/zimm mux. Rather than rely on the soft default
    // holding, we pin csr_imm_sel == 0 explicitly here so their behavior
    // stays correct and self-contained even if the soft default in the
    // seq_item ever changes.
    task do_write(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata);
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with {
            csr_addr == addr; funct3[1:0] == op; csr_enable == 1; mret == 0;
            csr_imm_sel == 1'b0; rd_1 == wdata; })
            `uvm_error("VSEQ", "randomize failed in do_write")
        finish_item(it, -1);
    endtask

    task do_noop();
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with { csr_enable == 0; mret == 0; })
            `uvm_error("VSEQ", "randomize failed in do_noop")
        finish_item(it, -1);
    endtask

    task do_mret();
        csr_decode_seq_item it;
        it = csr_decode_seq_item::type_id::create("it");
        start_item(it, -1, p_decode);
        if (!it.randomize() with { mret == 1; csr_enable == 0; })
            `uvm_error("VSEQ", "randomize failed in do_mret")
        finish_item(it, -1);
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
    endtask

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
    endtask

    task do_write_and_trap(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata,
                            bit exc, bit [3:0] exc_code, bit [31:0] pc, bit [31:0] mtval);
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        start_item(d_it, -1, p_decode);
        void'(d_it.randomize() with {
            csr_addr == addr; funct3[1:0] == op; csr_enable == 1;
            mret == 0; csr_imm_sel == 1'b0; rd_1 == wdata; });
        start_item(t_it, -1, p_trap);
        void'(t_it.randomize() with {
            exception_taken == exc; exception_code == exc_code;
            interrupt_taken == 0; pc_location == pc; mtval_data == mtval; });
        finish_item(d_it, -1);
        finish_item(t_it, -1);
    endtask

    task do_irq(bit sw, bit tmr, bit ext);
        csr_irq_seq_item it;
        it = csr_irq_seq_item::type_id::create("it");
        start_item(it, -1, p_irq);
        if (!it.randomize() with {
            irq_software == sw; irq_timer == tmr; irq_external == ext; })
            `uvm_error("VSEQ", "randomize failed in do_irq")
        finish_item(it, -1);
    endtask

    task settle(int unsigned cycles = 1);
        repeat (cycles) @(posedge vif.clk);
    endtask

endclass : csr_vseq_base


// =========================================================================
// 5.1 Sanity
// =========================================================================
class vseq_tc01_sanity_reset extends csr_vseq_base;
    `uvm_object_utils(vseq_tc01_sanity_reset)
    function new(string name = "vseq_tc01_sanity_reset"); super.new(name); endfunction
    task body();
        apply_reset(5);
        do_noop();
        do_irq(0, 0, 0);
        settle(2);
    endtask
endclass


// =========================================================================
// 5.2 Directed test cases (TC02-TC21)
// =========================================================================
class vseq_tc02_mstatus_write extends csr_vseq_base;
    `uvm_object_utils(vseq_tc02_mstatus_write)
    function new(string name = "vseq_tc02_mstatus_write"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h88);
        settle(2);
    endtask
endclass

class vseq_tc03_mie_set extends csr_vseq_base;
    `uvm_object_utils(vseq_tc03_mie_set)
    function new(string name = "vseq_tc03_mie_set"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MIE, `CSR_OP_WRITE, 32'h080);
        settle(1);
        do_write(`ADDR_MIE, `CSR_OP_SET, 32'h800);
        settle(2);
    endtask
endclass

class vseq_tc04_mie_clear extends csr_vseq_base;
    `uvm_object_utils(vseq_tc04_mie_clear)
    function new(string name = "vseq_tc04_mie_clear"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MIE, `CSR_OP_WRITE, 32'hFFF);
        settle(1);
        do_write(`ADDR_MIE, `CSR_OP_CLEAR, 32'h888);
        settle(2);
    endtask
endclass

class vseq_tc05_mtvec_direct extends csr_vseq_base;
    `uvm_object_utils(vseq_tc05_mtvec_direct)
    function new(string name = "vseq_tc05_mtvec_direct"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00001000);
        settle(2);
    endtask
endclass

class vseq_tc06_mtvec_vectored extends csr_vseq_base;
    `uvm_object_utils(vseq_tc06_mtvec_vectored)
    function new(string name = "vseq_tc06_mtvec_vectored"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00001001);
        settle(2);
    endtask
endclass

class vseq_tc07_mtvec_reserved_block extends csr_vseq_base;
    `uvm_object_utils(vseq_tc07_mtvec_reserved_block)
    function new(string name = "vseq_tc07_mtvec_reserved_block"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00001002);
        settle(1);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00001003);
        settle(2);
    endtask
endclass

class vseq_tc08_mepc_alignment extends csr_vseq_base;
    `uvm_object_utils(vseq_tc08_mepc_alignment)
    function new(string name = "vseq_tc08_mepc_alignment"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MEPC, `CSR_OP_WRITE, 32'hDEADBEEF);
        settle(2);
    endtask
endclass

class vseq_tc09_mscratch_rw extends csr_vseq_base;
    `uvm_object_utils(vseq_tc09_mscratch_rw)
    function new(string name = "vseq_tc09_mscratch_rw"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MSCRATCH, `CSR_OP_WRITE, 32'hCAFEBABE);
        settle(2);
    endtask
endclass

class vseq_tc10_mip_readonly extends csr_vseq_base;
    `uvm_object_utils(vseq_tc10_mip_readonly)
    function new(string name = "vseq_tc10_mip_readonly"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_irq(1, 0, 1);
        do_write(`ADDR_MIP, `CSR_OP_WRITE, 32'hFFFFFFFF);
        settle(2);
    endtask
endclass

class vseq_tc11_trapentry_exception extends csr_vseq_base;
    `uvm_object_utils(vseq_tc11_trapentry_exception)
    function new(string name = "vseq_tc11_trapentry_exception"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(1, `ECALL, 0, 4'h0, 32'h1000, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc12_trapentry_interrupt extends csr_vseq_base;
    `uvm_object_utils(vseq_tc12_trapentry_interrupt)
    function new(string name = "vseq_tc12_trapentry_interrupt"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(0, 4'h0, 1, `TIMER_INTERRUPT, 32'h2000, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc13_mret extends csr_vseq_base;
    `uvm_object_utils(vseq_tc13_mret)
    function new(string name = "vseq_tc13_mret"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MEPC, `CSR_OP_WRITE, 32'h4000);
        settle(1);
        do_mret();
        settle(2);
    endtask
endclass

class vseq_tc14_trappc_direct extends csr_vseq_base;
    `uvm_object_utils(vseq_tc14_trappc_direct)
    function new(string name = "vseq_tc14_trappc_direct"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00008000);
        settle(1);
        do_trap(1, `ECALL, 0, 4'h0, 32'h100, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc15_trappc_vectored_irq extends csr_vseq_base;
    `uvm_object_utils(vseq_tc15_trappc_vectored_irq)
    function new(string name = "vseq_tc15_trappc_vectored_irq"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00008001);
        settle(1);
        do_trap(0, 4'h0, 1, `TIMER_INTERRUPT, 32'h100, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc16_trappc_vectored_exception extends csr_vseq_base;
    `uvm_object_utils(vseq_tc16_trappc_vectored_exception)
    function new(string name = "vseq_tc16_trappc_vectored_exception"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00008001);
        settle(1);
        do_trap(1, `ECALL, 0, 4'h0, 32'h100, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc17_csr_op_noop extends csr_vseq_base;
    `uvm_object_utils(vseq_tc17_csr_op_noop)
    function new(string name = "vseq_tc17_csr_op_noop"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (10) do_noop();
        settle(2);
    endtask
endclass

class vseq_tc18_irq_lines_mip extends csr_vseq_base;
    `uvm_object_utils(vseq_tc18_irq_lines_mip)
    function new(string name = "vseq_tc18_irq_lines_mip"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_irq(1, 0, 0); settle(1);
        do_irq(0, 1, 0); settle(1);
        do_irq(0, 0, 1); settle(2);
    endtask
endclass

class vseq_tc19_priority_trap_over_write extends csr_vseq_base;
    `uvm_object_utils(vseq_tc19_priority_trap_over_write)
    function new(string name = "vseq_tc19_priority_trap_over_write"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_and_trap(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'hFFFFFFFF,
                           1, `ILLEGAL_INSTRUCTION, 32'h3000, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc20_priority_mret_over_write extends csr_vseq_base;
    `uvm_object_utils(vseq_tc20_priority_mret_over_write)
    function new(string name = "vseq_tc20_priority_mret_over_write"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_and_mret(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'hFFFFFFFF);
        settle(2);
    endtask
endclass

class vseq_tc21_priority_trap_over_mret extends csr_vseq_base;
    `uvm_object_utils(vseq_tc21_priority_trap_over_mret)
    function new(string name = "vseq_tc21_priority_trap_over_mret"); super.new(name); endfunction
    task body();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        apply_reset(3);
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        start_item(d_it, -1, p_decode);
        void'(d_it.randomize() with { mret == 1; csr_enable == 0; });
        start_item(t_it, -1, p_trap);
        void'(t_it.randomize() with {
            exception_taken == 1; exception_code == `ILLEGAL_INSTRUCTION;
            interrupt_taken == 0; pc_location == 32'h5000; mtval_data == 32'h0; });
        finish_item(d_it, -1);
        finish_item(t_it, -1);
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
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        csr_irq_seq_item    i_it;
        apply_reset(3);
        repeat (num_txns) begin
            d_it = csr_decode_seq_item::type_id::create("d_it");
            t_it = csr_trap_seq_item::type_id::create("t_it");
            i_it = csr_irq_seq_item::type_id::create("i_it");
            start_item(d_it, -1, p_decode); void'(d_it.randomize());
            start_item(t_it, -1, p_trap);   void'(t_it.randomize());
            start_item(i_it, -1, p_irq);    void'(i_it.randomize());
            finish_item(d_it, -1);
            finish_item(t_it, -1);
            finish_item(i_it, -1);
        end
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
class vseq_tc24_crand_round_robin extends csr_vseq_base;
    `uvm_object_utils(vseq_tc24_crand_round_robin)
    function new(string name = "vseq_tc24_crand_round_robin"); super.new(name); endfunction
    task body();
        bit [11:0] addrs[8] = '{12'h300, 12'h304, 12'h305, 12'h340,
                                 12'h341, 12'h342, 12'h343, 12'h344};
        apply_reset(3);
        repeat (2000) begin
            csr_decode_seq_item it = csr_decode_seq_item::type_id::create("it");
            bit [11:0] pick_addr = addrs[$urandom_range(0,7)];
            start_item(it, -1, p_decode);
            void'(it.randomize() with {
                csr_addr == pick_addr;
                csr_enable == 1; mret == 0;
                funct3[1:0] dist { 2'b01 := 50, 2'b10 := 25, 2'b11 := 25 };
            });
            finish_item(it, -1);
        end
    endtask
endclass

class vseq_tc25_crand_trap_heavy extends csr_vseq_base;
    `uvm_object_utils(vseq_tc25_crand_trap_heavy)
    function new(string name = "vseq_tc25_crand_trap_heavy"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (2000) begin
            csr_trap_seq_item it = csr_trap_seq_item::type_id::create("it");
            start_item(it, -1, p_trap);
            void'(it.randomize()); // uses c_trap_heavy default 40/40/20
            finish_item(it, -1);
        end
    endtask
endclass

class vseq_tc26_crand_irq_pattern extends csr_vseq_base;
    `uvm_object_utils(vseq_tc26_crand_irq_pattern)
    function new(string name = "vseq_tc26_crand_irq_pattern"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (2000) begin
            csr_irq_seq_item it = csr_irq_seq_item::type_id::create("it");
            start_item(it, -1, p_irq);
            void'(it.randomize());
            finish_item(it, -1);
            do_noop();
        end
    endtask
endclass

class vseq_tc27_crand_mtvec_mode_toggle extends csr_vseq_base;
    `uvm_object_utils(vseq_tc27_crand_mtvec_mode_toggle)
    function new(string name = "vseq_tc27_crand_mtvec_mode_toggle"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (500) begin
            bit mode = $urandom_range(0,1);
            do_write(`ADDR_MTVEC, `CSR_OP_WRITE, {28'h1000, 2'b00, mode, 1'b0} & 32'hFFFFFFFD | mode);
            settle(1);
            if ($urandom_range(0,1))
                do_trap(0, 4'h0, 1, $urandom_range(0,15), 32'h100, 32'h0);
            else
                do_trap(1, $urandom_range(0,15), 0, 4'h0, 32'h100, 32'h0);
            settle(1);
        end
    endtask
endclass

class vseq_tc28_crand_priority_storm extends csr_vseq_base;
    `uvm_object_utils(vseq_tc28_crand_priority_storm)
    function new(string name = "vseq_tc28_crand_priority_storm"); super.new(name); endfunction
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
            if ($urandom_range(0, 9) == 0) apply_reset(1);
        end
    endtask
endclass

class vseq_tc29_crand_mie_gate extends csr_vseq_base;
    `uvm_object_utils(vseq_tc29_crand_mie_gate)
    function new(string name = "vseq_tc29_crand_mie_gate"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (1000) begin
            do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, {$urandom} & 32'h88);
            settle(1);
        end
    endtask
endclass


// =========================================================================
// 5.5 Corner case test cases
// =========================================================================
class vseq_tc30_corner_reset_mid_trap extends csr_vseq_base;
    `uvm_object_utils(vseq_tc30_corner_reset_mid_trap)
    function new(string name = "vseq_tc30_corner_reset_mid_trap"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(1, `ECALL, 0, 4'h0, 32'h1000, 32'h0);
        apply_reset(3);
        settle(2);
    endtask
endclass

class vseq_tc31_corner_allcsr_allones extends csr_vseq_base;
    `uvm_object_utils(vseq_tc31_corner_allcsr_allones)
    function new(string name = "vseq_tc31_corner_allcsr_allones"); super.new(name); endfunction
    task body();
        bit [11:0] addrs[7] = '{12'h300, 12'h304, 12'h305, 12'h340,
                                 12'h341, 12'h342, 12'h343};
        apply_reset(3);
        foreach (addrs[i]) begin
            do_write(addrs[i], `CSR_OP_WRITE, 32'hFFFFFFFF);
            settle(1);
        end
        settle(2);
    endtask
endclass

class vseq_tc32_corner_mtvec_maxbase extends csr_vseq_base;
    `uvm_object_utils(vseq_tc32_corner_mtvec_maxbase)
    function new(string name = "vseq_tc32_corner_mtvec_maxbase"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'hFFFFFFFC);
        settle(1);
        do_trap(1, `ECALL, 0, 4'h0, 32'h100, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc33_corner_mtvec_vectored_maxcause extends csr_vseq_base;
    `uvm_object_utils(vseq_tc33_corner_mtvec_vectored_maxcause)
    function new(string name = "vseq_tc33_corner_mtvec_vectored_maxcause"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MTVEC, `CSR_OP_WRITE, 32'h00008001);
        settle(1);
        do_trap(0, 4'h0, 1, 4'hF, 32'h100, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc34_corner_mcause_interrupt_bit extends csr_vseq_base;
    `uvm_object_utils(vseq_tc34_corner_mcause_interrupt_bit)
    function new(string name = "vseq_tc34_corner_mcause_interrupt_bit"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(1, `ECALL, 0, 4'h0, 32'h100, 32'h0);
        settle(1);
        do_trap(0, 4'h0, 1, `TIMER_INTERRUPT, 32'h200, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc35_corner_mepc_zero_pc extends csr_vseq_base;
    `uvm_object_utils(vseq_tc35_corner_mepc_zero_pc)
    function new(string name = "vseq_tc35_corner_mepc_zero_pc"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(1, `ECALL, 0, 4'h0, 32'h0, 32'h0);
        settle(2);
    endtask
endclass

class vseq_tc36_corner_consecutive_traps extends csr_vseq_base;
    `uvm_object_utils(vseq_tc36_corner_consecutive_traps)
    function new(string name = "vseq_tc36_corner_consecutive_traps"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_trap(1, `ECALL, 0, 4'h0, 32'h1000, 32'h0);
        do_trap(1, `EBREAK, 0, 4'h0, 32'h2000, 32'h4);
        settle(2);
    endtask
endclass

class vseq_tc37_corner_mret_without_prior_trap extends csr_vseq_base;
    `uvm_object_utils(vseq_tc37_corner_mret_without_prior_trap)
    function new(string name = "vseq_tc37_corner_mret_without_prior_trap"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_mret();
        settle(2);
    endtask
endclass

class vseq_tc38_corner_unimplemented_csr extends csr_vseq_base;
    `uvm_object_utils(vseq_tc38_corner_unimplemented_csr)
    function new(string name = "vseq_tc38_corner_unimplemented_csr"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(12'h001, `CSR_OP_WRITE, 32'hDEADBEEF);
        settle(2);
    endtask
endclass


// =========================================================================
// 5.6 Error / illegal input cases
// =========================================================================
class vseq_tc39_illegal_simult_excp_interrupt extends csr_vseq_base;
    `uvm_object_utils(vseq_tc39_illegal_simult_excp_interrupt)
    function new(string name = "vseq_tc39_illegal_simult_excp_interrupt"); super.new(name); endfunction
    task body();
        csr_trap_seq_item it;
        apply_reset(3);
        it = csr_trap_seq_item::type_id::create("it");
        start_item(it, -1, p_trap);
        void'(it.randomize() with {
            exception_taken == 1; interrupt_taken == 1;
            exception_code == `ILLEGAL_INSTRUCTION;
            interrupt_code == `TIMER_INTERRUPT;
            pc_location == 32'h1000; mtval_data == 32'h0; });
        finish_item(it, -1);
        settle(2);
    endtask
endclass

class vseq_tc40_illegal_funct3_default extends csr_vseq_base;
    `uvm_object_utils(vseq_tc40_illegal_funct3_default)
    function new(string name = "vseq_tc40_illegal_funct3_default"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write(`ADDR_MSCRATCH, 2'b00, 32'hAAAAAAAA);
        settle(2);
    endtask
endclass

class vseq_tc41_illegal_mip_write_attempt extends csr_vseq_base;
    `uvm_object_utils(vseq_tc41_illegal_mip_write_attempt)
    function new(string name = "vseq_tc41_illegal_mip_write_attempt"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_irq(1, 1, 0);
        do_write(`ADDR_MIP, `CSR_OP_SET, 32'hFFFFFFFF);
        settle(2);
    endtask
endclass

class vseq_tc42_illegal_alloutputs_noxz extends csr_vseq_base;
    `uvm_object_utils(vseq_tc42_illegal_alloutputs_noxz)
    function new(string name = "vseq_tc42_illegal_alloutputs_noxz"); super.new(name); endfunction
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
        end
    endtask
endclass


// =========================================================================
// 5.7 Stress / back-to-back scenarios
// =========================================================================
class vseq_tc43_stress_rapid_csr_cycle extends csr_vseq_base;
    `uvm_object_utils(vseq_tc43_stress_rapid_csr_cycle)
    function new(string name = "vseq_tc43_stress_rapid_csr_cycle"); super.new(name); endfunction
    task body();
        bit [11:0] addrs[8] = '{12'h300, 12'h304, 12'h305, 12'h340,
                                 12'h341, 12'h342, 12'h343, 12'h344};
        bit [1:0]  ops[3]   = '{`CSR_OP_WRITE, `CSR_OP_SET, `CSR_OP_CLEAR};
        apply_reset(3);
        repeat (10000) begin
            int idx = $urandom_range(0,7);
            int oidx = $urandom_range(0,2);
            do_write(addrs[idx], ops[oidx], $urandom);
        end
    endtask
endclass

class vseq_tc44_stress_trap_mret_chain extends csr_vseq_base;
    `uvm_object_utils(vseq_tc44_stress_trap_mret_chain)
    function new(string name = "vseq_tc44_stress_trap_mret_chain"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (1000) begin
            do_trap(1, `ECALL, 0, 4'h0, $urandom, 32'h0);
            settle(1);
            do_mret();
            settle(1);
        end
    endtask
endclass

class vseq_tc45_stress_irq_flapping extends csr_vseq_base;
    `uvm_object_utils(vseq_tc45_stress_irq_flapping)
    function new(string name = "vseq_tc45_stress_irq_flapping"); super.new(name); endfunction
    task body();
        apply_reset(3);
        repeat (5000) begin
            do_irq($urandom_range(0,1), $urandom_range(0,1), $urandom_range(0,1));
        end
    endtask
endclass

class vseq_tc46_stress_max_duration extends csr_vseq_base;
    `uvm_object_utils(vseq_tc46_stress_max_duration)
    int unsigned num_cycles = 500000;
    function new(string name = "vseq_tc46_stress_max_duration"); super.new(name); endfunction
    task body();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        csr_irq_seq_item    i_it;
        apply_reset(3);
        repeat (num_cycles) begin
            d_it = csr_decode_seq_item::type_id::create("d_it");
            t_it = csr_trap_seq_item::type_id::create("t_it");
            i_it = csr_irq_seq_item::type_id::create("i_it");
            start_item(d_it, -1, p_decode); void'(d_it.randomize());
            start_item(t_it, -1, p_trap);   void'(t_it.randomize());
            start_item(i_it, -1, p_irq);    void'(i_it.randomize());
            finish_item(d_it, -1);
            finish_item(t_it, -1);
            finish_item(i_it, -1);
        end
    endtask
endclass

// =========================================================================
// TC47: toggle-coverage closure for unused csr_addr bit ranges
// -------------------------------------------------------------------------
// csr_addr[7], csr_addr[5:3], and csr_addr[11:10] never toggled in the
// regression because every architected/tested address (0x300, 0x304,
// 0x305, 0x340-0x344, plus TC38's 0x001) happens to hold 0 in exactly
// those bit positions. These addresses are all unimplemented (fall to
// the DUT's `default: ;` no-op case and A13's csr_rdata==0 check), so
// hitting them is safe and behaves identically to TC38 -- this just
// walks a few more unimplemented addresses chosen specifically to set
// each gap bit high, then returns to ADDR_MSTATUS (all-zero in those
// positions) to force the 1->0 transition too.
// =========================================================================
class vseq_tc47_toggle_unused_addr_bits extends csr_vseq_base;
    `uvm_object_utils(vseq_tc47_toggle_unused_addr_bits)
    function new(string name = "vseq_tc47_toggle_unused_addr_bits"); super.new(name); endfunction
    task body();
        apply_reset(3);

        // csr_addr[7] = 1 (0->1), then back to 0 via ADDR_MSTATUS (1->0)
        do_write(12'h080, `CSR_OP_WRITE, 32'h0);
        settle(1);
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h0);
        settle(1);

        // csr_addr[5:3] = 111 (0->1), then back to 0
        do_write(12'h038, `CSR_OP_WRITE, 32'h0);
        settle(1);
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h0);
        settle(1);

        // csr_addr[11:10] = 11 (0->1), then back to 0
        do_write(12'hC00, `CSR_OP_WRITE, 32'h0);
        settle(1);
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h0);
        settle(2);
    endtask
endclass

// =========================================================================
// TC48: closes remaining cx_addr_op / cx_mie_op cross gaps
// -------------------------------------------------------------------------
// TC40 already proved funct3[1:0]==2'b00 ("noop" encoding) is legal and
// reachable via do_write()'s explicit op argument, but only exercised it
// against ADDR_MSCRATCH -- leaving cx_addr_op's other 7 {addr}x{noop}
// bins uncovered. Separately, cx_mie_op never sampled {mie_on, noop}
// because no noop-encoded access happened while global_mie was asserted
// (TC29 is the only place global_mie is turned on, via mstatus mask
// 0x88, and it never issues a funct3==00 access afterward).
//
// This vseq closes both gaps in one pass: enable global_mie the same way
// TC29 does, then sweep the funct3==00 write across all 8 CSR addresses
// (same addr set/ordering as TC43), which simultaneously supplies the
// missing {mip,mtval,mcause,mepc,mtvec,mie,mstatus} x noop bins for
// cx_addr_op and the missing mie_on x auto[0] bin for cx_mie_op.
// =========================================================================
class vseq_tc48_noop_cross_closure extends csr_vseq_base;
    `uvm_object_utils(vseq_tc48_noop_cross_closure)
    function new(string name = "vseq_tc48_noop_cross_closure"); super.new(name); endfunction
    task body();
        bit [11:0] addrs[8] = '{12'h300, 12'h304, 12'h305, 12'h340,
                                 12'h341, 12'h342, 12'h343, 12'h344};
        apply_reset(3);

        // Explicitly clear any stale trap/mret state left driven from an
        // earlier vseq in the regression (trap_driver/decode_driver are
        // independent free-running drivers -- their last-driven values
        // persist across vseq boundaries). STEP 4's priority is
        // reset > trap entry > mret > CSR write, so a stuck
        // exception_taken/interrupt_taken would silently block every CSR
        // write below, including the MIE-enabling write, without ever
        // producing an error -- the write just never lands.
        do_trap(0, 4'h0, 0, 4'h0, 32'h0, 32'h0);
        settle(1);
        do_mret();
        settle(1);

        // turn global_mie on (bit 3 of mstatus, per header.vh MSTATUS_MIE_BIT)
        do_write(`ADDR_MSTATUS, `CSR_OP_WRITE, 32'h88);
        settle(1);

        // sweep funct3[1:0]==00 ("noop" op encoding) across all 8 addresses
        // while global_mie stays asserted
        foreach (addrs[i]) begin
            do_write(addrs[i], 2'b00, 32'hAAAAAAAA);
            settle(1);
        end
        settle(2);
    endtask
endclass

// =========================================================================
// 5.8 Full regression — runs every TC01-TC46 vseq back to back in one test
// -------------------------------------------------------------------------
// Lets a single +UVM_TESTNAME=csr_regression_test invocation exercise the
// entire plan sequentially, so run.sh can stay a simple one-shot
// compile -> simulate -> coverage-report script instead of looping over
// 46 separate UVM_TESTNAME invocations from bash.
//
// NOTE: TC23 (50k txns) and TC46 (500k cycles) are the long poles here —
// packaging everything into one test doesn't make it faster, it just
// changes how it's invoked.
// =========================================================================
class vseq_csr_regression extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_regression)

    function new(string name = "vseq_csr_regression");
        super.new(name);
    endfunction

    // helper: wire up sequencer/vif handles on a sub-vseq and run it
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
// REV 2 ADDITIONS -- STEP 0 mux (rd_1 / zimm / csr_imm_sel) coverage
// -------------------------------------------------------------------------
// The RTL didn't change (rd_1/zimm/csr_imm_sel were already inputs and the
// mux was already internal), but the Rev 2 verif plan adds dedicated mux
// stimulus (plan section 5.2/5.5/5.6/5.7/5.8, TC17-24/29/35-38/44/49).
// These vseqs are new, appended after the original 46 rather than
// renumbered to match the doc's TC IDs 1:1 -- the doc's exact numbering
// isn't load-bearing, what matters is that F23/F24, A19, and CG8 all get
// genuinely exercised. Each vseq's header comment cites which doc TC(s)
// it covers.
//
// ROOT-CAUSE FIX (this rev): csr_imm_sel and zimm on csr_decode_seq_item
// were plain `bit` fields, not `rand`. Every do_write_mux() call below
// constrains them via randomize() with{...}, but a non-rand field is
// treated by the solver as a fixed constant equal to its current value
// (0). So "csr_imm_sel == 1" reduced to the unsatisfiable "0 == 1",
// randomize() failed on essentially every mux-directed call, and because
// a failed randomize() leaves the item at its prior (default) values,
// csr_enable also silently stayed 0 -- i.e. none of these "writes" ever
// actually drove a write. That is the dominant source of the ~5000 VSEQ
// errors (TC49's 5000-iteration loop alone accounts for most of them),
// with the 598 SB errors as a knock-on effect of decode items that never
// fired.
//
// Fix applied in the seq_item (csr_decode_seq_item, not shown in this
// file): csr_imm_sel and zimm are now declared `rand`, with a `soft`
// default of 0 so sequences that never mention them (the original 46
// TCs' do_write/do_write_and_mret/do_write_and_trap helpers) keep
// behaving exactly as before. Those three helpers now also pin
// csr_imm_sel == 0 explicitly in their own with{} blocks (see
// csr_vseq_base above) so their correctness doesn't quietly depend on
// the soft default holding.
// =========================================================================

// ---- helper: drive one decode item with explicit mux fields ------------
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
    endtask
endclass : csr_vseq_mux_base


// TC17: csr_imm_sel=0, WRITE via rd_1 -- full 32-bit passthrough (F23)
class vseq_mux_tc17_imm0_write_rd1 extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc17_imm0_write_rd1)
    function new(string name = "vseq_mux_tc17_imm0_write_rd1"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hDEAD_BEEF, 5'h00);
        settle(2);
    endtask
endclass

// TC18: csr_imm_sel=1, WRITE via zimm=max -- rd_1 must be fully ignored (F24)
class vseq_mux_tc18_imm1_write_zimm_max extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc18_imm1_write_zimm_max)
    function new(string name = "vseq_mux_tc18_imm1_write_zimm_max"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFF, 5'h1F);
        settle(2);
    endtask
endclass

// TC19: csr_imm_sel=1, zimm=0 -- all 32 bits must read back zero
class vseq_mux_tc19_imm1_zero_zimm extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc19_imm1_zero_zimm)
    function new(string name = "vseq_mux_tc19_imm1_zero_zimm"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFF, 5'h00);
        settle(2);
    endtask
endclass

// TC20: csr_imm_sel=1, SET via zimm -- upper 27 bits of the mask are 0,
// so only the lower 5 bits of mscratch should change
class vseq_mux_tc20_imm1_set_zimm extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc20_imm1_set_zimm)
    function new(string name = "vseq_mux_tc20_imm1_set_zimm"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hFFFF_FF00, 5'h00);
        settle(1);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_SET, 1'b1, 32'h0, 5'h0F);
        settle(2);
    endtask
endclass

// TC21: csr_imm_sel=1, CLEAR via zimm -- upper 27 bits of the mask are 0,
// so upper mscratch bits must remain untouched (stay all-ones)
class vseq_mux_tc21_imm1_clear_zimm extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc21_imm1_clear_zimm)
    function new(string name = "vseq_mux_tc21_imm1_clear_zimm"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hFFFF_FFFF, 5'h00);
        settle(1);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_CLEAR, 1'b1, 32'h0, 5'h15);
        settle(2);
    endtask
endclass

// TC22: same 32-bit value via both paths should produce identical results
class vseq_mux_tc22_imm0_vs_imm1_same_result extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc22_imm0_vs_imm1_same_result)
    function new(string name = "vseq_mux_tc22_imm0_vs_imm1_same_result"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'h0000_001F, 5'h00);
        settle(1);
        do_write_mux(`ADDR_MCAUSE, `CSR_OP_WRITE, 1'b1, 32'h0, 5'h1F);
        settle(2);
    endtask
endclass

// TC23: csr_imm_sel=1, sweep zimm through all 32 values (CG8 closure)
class vseq_mux_tc23_imm1_all_zimm_values extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc23_imm1_all_zimm_values)
    function new(string name = "vseq_mux_tc23_imm1_all_zimm_values"); super.new(name); endfunction
    task body();
        apply_reset(3);
        for (int z = 0; z < 32; z++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFF, z[4:0]);
            settle(1);
        end
        settle(2);
    endtask
endclass

// TC24: alternate csr_imm_sel every cycle -- no bleed-through either way
class vseq_mux_tc24_toggle_between_ops extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc24_toggle_between_ops)
    function new(string name = "vseq_mux_tc24_toggle_between_ops"); super.new(name); endfunction
    task body();
        apply_reset(3);
        for (int i = 0; i < 16; i++) begin
            bit sel = i[0];
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, sel,
                         $urandom | 32'h1, $urandom_range(1, 31));
        end
        settle(2);
    endtask
endclass

// TC29: csr_imm_sel forced 1, zimm swept 0-31, rd_1 randomised each time
// (rd_1 must have zero effect) -- constrained-random CG8 closure
class vseq_mux_tc29_crand_all_zimm extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc29_crand_all_zimm)
    function new(string name = "vseq_mux_tc29_crand_all_zimm"); super.new(name); endfunction
    task body();
        apply_reset(3);
        for (int z = 0; z < 32; z++) begin
            do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, $urandom, z[4:0]);
            settle(1);
        end
    endtask
endclass

// TC35: csr_imm_sel=1, zimm=max, rd_1=all-ones -- rd_1 must be fully
// masked out (upper 27 bits stay 0 despite rd_1 being all-ones)
class vseq_mux_tc35_corner_maxzimm_allones_rd1 extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc35_corner_maxzimm_allones_rd1)
    function new(string name = "vseq_mux_tc35_corner_maxzimm_allones_rd1"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFF, 5'h1F);
        settle(2);
    endtask
endclass

// TC36: csr_imm_sel=0, rd_1=all-ones, zimm=0 -- zimm must have NO effect
class vseq_mux_tc36_corner_maxrd1_zerozimm extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc36_corner_maxrd1_zerozimm)
    function new(string name = "vseq_mux_tc36_corner_maxrd1_zerozimm"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hFFFF_FFFF, 5'h00);
        settle(2);
    endtask
endclass

// TC37: toggle csr_imm_sel rapidly, then reset -- reset must zero
// everything regardless of whatever the mux was selecting
class vseq_mux_tc37_corner_toggle_at_reset extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc37_corner_toggle_at_reset)
    function new(string name = "vseq_mux_tc37_corner_toggle_at_reset"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b0, 32'hAAAA_AAAA, 5'h00);
        settle(1);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'h0, 5'h1F);
        apply_reset(3);
        settle(2);
    endtask
endclass

// TC38: csr_imm_sel=1 simultaneous with a trap -- trap must win regardless
// of the mux; mux output is irrelevant that cycle
class vseq_mux_tc38_corner_imm1_during_trap extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc38_corner_imm1_during_trap)
    function new(string name = "vseq_mux_tc38_corner_imm1_during_trap"); super.new(name); endfunction
    task body();
        csr_decode_seq_item d_it;
        csr_trap_seq_item   t_it;
        apply_reset(3);
        d_it = csr_decode_seq_item::type_id::create("d_it");
        t_it = csr_trap_seq_item::type_id::create("t_it");
        start_item(d_it, -1, p_decode);
        void'(d_it.randomize() with {
            csr_addr == `ADDR_MSCRATCH; csr_enable == 1; mret == 0;
            csr_imm_sel == 1; zimm == 5'h1F; });
        start_item(t_it, -1, p_trap);
        void'(t_it.randomize() with {
            exception_taken == 1; exception_code == `ILLEGAL_INSTRUCTION;
            interrupt_taken == 0; pc_location == 32'h6000; mtval_data == 32'h0; });
        finish_item(d_it, -1);
        finish_item(t_it, -1);
        settle(2);
    endtask
endclass

// TC44: csr_imm_sel=1, rd_1's upper 27 bits deliberately differ from
// zimm's zero-extension -- confirms rd_1 has zero influence when
// csr_imm_sel selects zimm
class vseq_mux_tc44_illegal_upper_rd1_ignored extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc44_illegal_upper_rd1_ignored)
    function new(string name = "vseq_mux_tc44_illegal_upper_rd1_ignored"); super.new(name); endfunction
    task body();
        apply_reset(3);
        do_write_mux(`ADDR_MSCRATCH, `CSR_OP_WRITE, 1'b1, 32'hFFFF_FFFE, 5'h01);
        settle(2);
    endtask
endclass

// TC49: alternate csr_imm_sel every cycle at speed, rd_1/zimm/addr all
// random, 5000 cycles -- stress closure for CG8 + A19
class vseq_mux_tc49_stress_toggle_fullspeed extends csr_vseq_mux_base;
    `uvm_object_utils(vseq_mux_tc49_stress_toggle_fullspeed)
    function new(string name = "vseq_mux_tc49_stress_toggle_fullspeed"); super.new(name); endfunction
    task body();
        bit [11:0] addrs[8] = '{12'h300, 12'h304, 12'h305, 12'h340,
                                 12'h341, 12'h342, 12'h343, 12'h344};
        apply_reset(3);
        for (int i = 0; i < 5000; i++) begin
            do_write_mux(addrs[$urandom_range(0,7)], $urandom_range(1,3),
                         i[0], $urandom, $urandom_range(0,31));
        end
    endtask
endclass


// -------------------------------------------------------------------------
// Mux-focused regression vseq: runs all the above in order. Kept separate
// from vseq_csr_regression (rather than folded in) so the mux suite can be
// run on its own via csr_mux_regression_test if desired.
// -------------------------------------------------------------------------
class vseq_csr_mux_regression extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_mux_regression)

    function new(string name = "vseq_csr_mux_regression");
        super.new(name);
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
// UPDATED vseq_csr_regression_rev2 -- replace the existing class in
// CsrUnit_seq.sv with this version so TC47 runs as part of the full
// rev2 regression alongside the original 46 TCs and the mux suite.
// =========================================================================
class vseq_csr_regression_rev2 extends csr_vseq_base;
    `uvm_object_utils(vseq_csr_regression_rev2)

    function new(string name = "vseq_csr_regression_rev2");
        super.new(name);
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
