// ============================================================
// TrapHandler_seq.sv — Sequences for TrapHandler
// ============================================================

`include "header.vh"

// ------------------------------------------------------------
// Base sequence — random stimulus
// ------------------------------------------------------------
class TrapHandler_base_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_base_seq)

    int unsigned num_transactions = 100;

    function new(string name = "TrapHandler_base_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        repeat (num_transactions) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_base_seq

// ------------------------------------------------------------
// No-trap sequence — all sources de-asserted
// ------------------------------------------------------------
class TrapHandler_no_trap_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_no_trap_seq)

    function new(string name = "TrapHandler_no_trap_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        repeat (20) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                illegal_inst                 == 0;
                misalign_load                == 0;
                misalign_store               == 0;
                load_fault                   == 0;
                store_fault                  == 0;
                instruction_access_fault     == 0;
                ecall                        == 0;
                ebreak                       == 0;
                instruction_address_misalign == 0;
                irq_external                 == 0;
                irq_timer                    == 0;
                irq_software                 == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_no_trap_seq

// ------------------------------------------------------------
// External interrupt sequence
// ------------------------------------------------------------
class TrapHandler_ext_irq_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_ext_irq_seq)

    function new(string name = "TrapHandler_ext_irq_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        // With MIE (all enabled)
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits inside {`MIE, `MEIE};
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
        // Masked — global_mie off
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 0;
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
        // Masked — wrong mie_bits
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits inside {`MTIE, `MSIE, 32'd0};
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_ext_irq_seq

// ------------------------------------------------------------
// Timer interrupt sequence
// ------------------------------------------------------------
class TrapHandler_timer_irq_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_timer_irq_seq)

    function new(string name = "TrapHandler_timer_irq_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_timer == 1; global_mie == 1;
                mie_bits inside {`MIE, `MTIE};
                irq_external == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_timer_irq_seq

// ------------------------------------------------------------
// Software interrupt sequence
// ------------------------------------------------------------
class TrapHandler_sw_irq_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_sw_irq_seq)

    function new(string name = "TrapHandler_sw_irq_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_software == 1; global_mie == 1;
                mie_bits inside {`MIE, `MSIE};
                irq_external == 0; irq_timer == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_sw_irq_seq

// ------------------------------------------------------------
// Exception sequences (one per exception type)
// ------------------------------------------------------------

// Instruction Access Fault
class TrapHandler_iaf_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_iaf_seq)
    function new(string name = "TrapHandler_iaf_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                instruction_access_fault == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Illegal Instruction
class TrapHandler_illegal_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_illegal_seq)
    function new(string name = "TrapHandler_illegal_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                illegal_inst == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Misaligned Load
class TrapHandler_misalign_load_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_misalign_load_seq)
    function new(string name = "TrapHandler_misalign_load_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                misalign_load == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_store == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                bad_address != 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Misaligned Store
class TrapHandler_misalign_store_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_misalign_store_seq)
    function new(string name = "TrapHandler_misalign_store_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                misalign_store == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                bad_address != 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Load Fault
class TrapHandler_load_fault_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_load_fault_seq)
    function new(string name = "TrapHandler_load_fault_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                load_fault == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                bad_address != 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Store Fault
class TrapHandler_store_fault_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_store_fault_seq)
    function new(string name = "TrapHandler_store_fault_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                store_fault == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0; load_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                bad_address != 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Instruction Address Misalign
class TrapHandler_iam_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_iam_seq)
    function new(string name = "TrapHandler_iam_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                instruction_address_misalign == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
                jalr_pc[1:0] != 2'b00;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Ecall
class TrapHandler_ecall_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_ecall_seq)
    function new(string name = "TrapHandler_ecall_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                ecall == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// Ebreak
class TrapHandler_ebreak_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_ebreak_seq)
    function new(string name = "TrapHandler_ebreak_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                ebreak == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ------------------------------------------------------------
// Priority test — interrupt beats exception
// ------------------------------------------------------------
class TrapHandler_priority_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_priority_seq)

    function new(string name = "TrapHandler_priority_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        // irq_external + illegal_inst simultaneously → external IRQ wins
        repeat (10) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            item.c_one_hot_exception.constraint_mode(0);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits inside {`MIE, `MEIE};
                illegal_inst == 1;
                irq_timer == 0; irq_software == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0;
                ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

endclass : TrapHandler_priority_seq

// ============================================================
// ADDITIONAL SEQUENCES — added to close COND and TOGGLE gaps
// ============================================================

// ------------------------------------------------------------
// Masked IRQ sequences — irq active but mie_bits wrong
// Closes the COND branches: (irq && global_mie && mie_bits==X) = FALSE
// because mie_bits doesn't match that interrupt source
// ------------------------------------------------------------
class TrapHandler_masked_irq_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_masked_irq_seq)

    function new(string name = "TrapHandler_masked_irq_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;

        // irq_external=1, global_mie=1, but mie_bits=MTIE (not MEIE/MIE) → masked
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits inside {`MTIE, `MSIE, 32'd0};
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // irq_timer=1, global_mie=1, mie_bits=MEIE → masked
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_timer == 1; global_mie == 1;
                mie_bits inside {`MEIE, `MSIE, 32'd0};
                irq_external == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // irq_software=1, global_mie=1, mie_bits=MEIE → masked
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_software == 1; global_mie == 1;
                mie_bits inside {`MEIE, `MTIE, 32'd0};
                irq_external == 0; irq_timer == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // All three IRQs active, global_mie=0 → all masked
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            item.c_one_hot_exception.constraint_mode(0);
            if (!item.randomize() with {
                irq_external == 1; irq_timer == 1; irq_software == 1;
                global_mie == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass : TrapHandler_masked_irq_seq
           
// ------------------------------------------------------------
// Toggle walker — forces every bit of if_id_pc_out, mie_bits,
// inst_out, bad_address, jalr_pc, current_pc to walk 0→1 and
// 1→0, closing the TOGGLE gap on wide inputs the DUT ignores
// ------------------------------------------------------------
class TrapHandler_toggle_walk_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_toggle_walk_seq)

    function new(string name = "TrapHandler_toggle_walk_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;

        // Walk a 1 through all 32 bits of if_id_pc_out, mie_bits, inst_out
        for (int b = 0; b < 32; b++) begin
            // bit = 1
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                // no trap source active — just exercising input bits
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                irq_external == 0; irq_timer == 0; irq_software == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.if_id_pc_out = 32'h0000_0000;
            item.if_id_pc_out[b] = 1'b1;
            // mie_bits: walk through every bit so all toggle
            item.mie_bits = 32'h0000_0000;
            item.mie_bits[b] = 1'b1;
            item.inst_out = 32'hFFFF_FFFF;
            item.inst_out[b] = 1'b0;
            finish_item(item);

            // bit = 0
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
                irq_external == 0; irq_timer == 0; irq_software == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.if_id_pc_out = 32'hFFFF_FFFF;
            item.if_id_pc_out[b] = 1'b0;
            item.mie_bits = 32'hFFFF_FFFF;
            item.mie_bits[b] = 1'b0;
            item.inst_out = 32'h0000_0000;
            item.inst_out[b] = 1'b1;
            finish_item(item);
        end

        // Also walk bad_address with misalign_load to get DUT output to toggle
        for (int b = 0; b < 32; b++) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                misalign_load == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_store == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.bad_address = 32'h0000_0001;
            item.bad_address[b] = 1'b1;
            finish_item(item);

            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                misalign_load == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_store == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.bad_address = 32'hFFFF_FFFE;
            item.bad_address[b] = 1'b0;
            finish_item(item);
        end

    endtask

endclass : TrapHandler_toggle_walk_seq

// ============================================================
// NEW: TrapHandler_cond_close_seq
// Closes condition coverage on the OR sub-expression:
//   (mie_bits == MIE || mie_bits == MEIE/MTIE/MSIE) = FALSE
// by driving irq=1, global_mie=1, but mie_bits = a valid
// non-zero value that does NOT enable that specific IRQ source.
// This is the one path the masked_irq_seq misses because it
// also uses mie_bits=0 which doesn't exercise the OR=F branch
// with both comparisons independently false.
// ============================================================
class TrapHandler_cond_close_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_cond_close_seq)

    function new(string name = "TrapHandler_cond_close_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;

        // --- External IRQ: irq_ext=1, global_mie=1, mie_bits=MTIE ---
        // Forces: (mie_bits==MIE)=F AND (mie_bits==MEIE)=F → OR = FALSE
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits == `MTIE;
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // --- External IRQ: irq_ext=1, global_mie=1, mie_bits=MSIE ---
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_external == 1; global_mie == 1;
                mie_bits == `MSIE;
                irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // --- Timer IRQ: irq_timer=1, global_mie=1, mie_bits=MEIE ---
        // Forces: (mie_bits==MIE)=F AND (mie_bits==MTIE)=F → OR = FALSE
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_timer == 1; global_mie == 1;
                mie_bits == `MEIE;
                irq_external == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // --- Timer IRQ: irq_timer=1, global_mie=1, mie_bits=MSIE ---
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_timer == 1; global_mie == 1;
                mie_bits == `MSIE;
                irq_external == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // --- Software IRQ: irq_sw=1, global_mie=1, mie_bits=MEIE ---
        // Forces: (mie_bits==MIE)=F AND (mie_bits==MSIE)=F → OR = FALSE
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_software == 1; global_mie == 1;
                mie_bits == `MEIE;
                irq_external == 0; irq_timer == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // --- Software IRQ: irq_sw=1, global_mie=1, mie_bits=MTIE ---
        repeat (5) begin
            item = TrapHandler_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                irq_software == 1; global_mie == 1;
                mie_bits == `MTIE;
                irq_external == 0; irq_timer == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                instruction_access_fault == 0; ecall == 0; ebreak == 0;
                instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

    endtask

endclass : TrapHandler_cond_close_seq

// ============================================================
// NEW: TrapHandler_pc_toggle_seq
// Closes toggle coverage on id_ex_pc_out (→ pc_location),
// current_pc (→ mtval_data via iaf), jalr_pc (→ mtval_data
// via iam), including bits [1:0] which c_pc_aligned normally
// locks to 0. Uses toggle_mode=1 to unlock the constraint,
// then overrides values post-randomize.
// ============================================================
class TrapHandler_pc_toggle_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_pc_toggle_seq)

    function new(string name = "TrapHandler_pc_toggle_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;

        for (int b = 0; b < 32; b++) begin

            // --- id_ex_pc_out bit[b] = 1  (illegal_inst → pc_location = id_ex_pc_out) ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                illegal_inst == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; misalign_load == 0;
                misalign_store == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.id_ex_pc_out        = 32'h0000_0000;
            item.id_ex_pc_out[b]     = 1'b1;
            item.inst_out            = 32'hFFFF_FFFF;
            finish_item(item);

            // --- id_ex_pc_out bit[b] = 0 ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                illegal_inst == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; misalign_load == 0;
                misalign_store == 0; load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.id_ex_pc_out        = 32'hFFFF_FFFF;
            item.id_ex_pc_out[b]     = 1'b0;
            item.inst_out            = 32'h0000_0000;
            finish_item(item);

            // --- current_pc bit[b] = 1  (iaf → mtval_data = current_pc) ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                instruction_access_fault == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.current_pc      = 32'h0000_0000;
            item.current_pc[b]   = 1'b1;
            item.id_ex_pc_out    = 32'hAAAA_AAAC;
            finish_item(item);

            // --- current_pc bit[b] = 0 ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                instruction_access_fault == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                illegal_inst == 0; misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0; instruction_address_misalign == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.current_pc      = 32'hFFFF_FFFF;
            item.current_pc[b]   = 1'b0;
            item.id_ex_pc_out    = 32'h5555_5554;
            finish_item(item);

            // --- jalr_pc bit[b] = 1  (iam → mtval_data = jalr_pc) ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                instruction_address_misalign == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.jalr_pc     = 32'h0000_0001;   // LSB=1 keeps it misaligned
            item.jalr_pc[b]  = 1'b1;
            finish_item(item);

            // --- jalr_pc bit[b] = 0 ---
            item = TrapHandler_seq_item::type_id::create("item");
            item.toggle_mode = 1;
            start_item(item);
            if (!item.randomize() with {
                instruction_address_misalign == 1;
                irq_external == 0; irq_timer == 0; irq_software == 0;
                instruction_access_fault == 0; illegal_inst == 0;
                misalign_load == 0; misalign_store == 0;
                load_fault == 0; store_fault == 0;
                ecall == 0; ebreak == 0;
            })
                `uvm_fatal("SEQ", "Randomization failed")
            item.jalr_pc     = 32'hFFFF_FFFE;
            item.jalr_pc[b]  = 1'b0;
            // if b==0, bit1 keeps it misaligned; if b==1, bit0 keeps it misaligned
            if (b == 0) item.jalr_pc[1] = 1'b1;
            if (b == 1) item.jalr_pc[0] = 1'b1;
            finish_item(item);

        end

    endtask

endclass : TrapHandler_pc_toggle_seq

// ============================================================
// NEW: TrapHandler_zero_pc_seq
// Closes: cp_pc_location_nz.zero bin in covergroup.
// so that pc_location=0 while trap_taken=1.
// Closes: cp_pc_location_nz.zero bin in covergroup.
// ============================================================
class TrapHandler_zero_pc_seq extends uvm_sequence #(TrapHandler_seq_item);

    `uvm_object_utils(TrapHandler_zero_pc_seq)

    function new(string name = "TrapHandler_zero_pc_seq");
        super.new(name);
    endfunction

    task body();
        TrapHandler_seq_item item;
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
    illegal_inst == 1;
    id_ex_pc_out == 32'h0000_0000;
    irq_external == 0; irq_timer == 0; irq_software == 0;
    instruction_access_fault == 0; misalign_load == 0;
    misalign_store == 0; load_fault == 0; store_fault == 0;
    ecall == 0; ebreak == 0; instruction_address_misalign == 0;})
    `uvm_fatal("SEQ", "Randomization failed for zero_pc_seq")
// remove the manual item.id_ex_pc_out = line entirely // pc_location=0 while trap_taken=1
        finish_item(item);
    endtask

endclass : TrapHandler_zero_pc_seq


class TrapHandler_mie_zero_cross_seq extends uvm_sequence #(TrapHandler_seq_item);
    `uvm_object_utils(TrapHandler_mie_zero_cross_seq)
    function new(string name="TrapHandler_mie_zero_cross_seq"); super.new(name); endfunction
    task body();
        TrapHandler_seq_item item;
        // irq_external=1, global_mie=1, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_external==1; global_mie==1; mie_bits==32'd0;
            irq_timer==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);
        // irq_external=1, global_mie=0, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_external==1; global_mie==0; mie_bits==32'd0;
            irq_timer==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);
        // irq_timer=1, global_mie=1, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_timer==1; global_mie==1; mie_bits==32'd0;
            irq_external==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);
        // irq_timer=1, global_mie=0, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_timer==1; global_mie==0; mie_bits==32'd0;
            irq_external==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);
        // irq_software=1, global_mie=1, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_software==1; global_mie==1; mie_bits==32'd0;
            irq_external==0; irq_timer==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);
        // irq_software=1, global_mie=0, mie_bits=0
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_software==1; global_mie==0; mie_bits==32'd0;
            irq_external==0; irq_timer==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed") finish_item(item);

        // irq_external=1, global_mie=0, mie_bits=MTIE  (closes tmr_only+mie_off bin)
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_external==1; global_mie==0; mie_bits==`MTIE;
            irq_timer==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed")
        finish_item(item);
        // irq_external=1, global_mie=0, mie_bits=MEIE  (closes ext_only+mie_off bin)
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_external==1; global_mie==0; mie_bits==`MEIE;
            irq_timer==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed")
        finish_item(item);
        // irq_software=1, global_mie=1, mie_bits=MEIE  (closes ext_only+mie_on bin)
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_software==1; global_mie==1; mie_bits==`MEIE;
            irq_external==0; irq_timer==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed")
        finish_item(item);

        // irq_timer=1, global_mie=0, mie_bits=MEIE  (closes ext_only+mie_off bin)
        item = TrapHandler_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with { irq_timer==1; global_mie==0; mie_bits==`MEIE;
            irq_external==0; irq_software==0; illegal_inst==0; misalign_load==0;
            misalign_store==0; load_fault==0; store_fault==0;
            instruction_access_fault==0; ecall==0; ebreak==0;
            instruction_address_misalign==0; })
            `uvm_fatal("SEQ","Rand failed")
        finish_item(item);
    endtask
endclass : TrapHandler_mie_zero_cross_seq
