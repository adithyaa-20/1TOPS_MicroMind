//-----------------------------------------------------------------------
// RegisterFile_seq.sv
//-----------------------------------------------------------------------
class RegisterFile_base_seq extends uvm_sequence #(RegisterFile_seq_item);
    `uvm_object_utils(RegisterFile_base_seq)
    function new(string name = "RegisterFile_base_seq");
        super.new(name);
    endfunction

    // Directed single-transaction helper: drives exactly the values given,
    // no randomization (so it can never fail on a constraint).
    task send(bit wr, bit [4:0] s1, bit [4:0] s2, bit [4:0] d, bit [31:0] data);
        RegisterFile_seq_item req;
        req = RegisterFile_seq_item::type_id::create("req");
        start_item(req);
        req.reg_wr = wr;
        req.rs1    = s1;
        req.rs2    = s2;
        req.rd     = d;
        req.wd     = data;
        finish_item(req);
    endtask

    // Unique, non-trivial value per address (used by several new sequences)
    function bit [31:0] uniq(int a);
        return {8'hA5, a[7:0], ~a[7:0], 8'h3C ^ a[7:0]};
    endfunction
endclass

//-------------------------------------------------------------
// Fully random read/write traffic
//-------------------------------------------------------------
class RegisterFile_random_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_random_seq)
    rand int unsigned num_items = 200;
    function new(string name = "RegisterFile_random_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        repeat (num_items) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

//-------------------------------------------------------------
// Directed: hammer x0 with writes, rs1 always points at x0
//-------------------------------------------------------------
class RegisterFile_x0_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_x0_seq)
    function new(string name = "RegisterFile_x0_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        repeat (20) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    rd     == 0;
                    reg_wr == 1;
                    rs1    == 0;
                    rs2    inside {[1:31]};
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

//-------------------------------------------------------------
// Directed: write every non-zero address then read it back next cycle
//-------------------------------------------------------------
class RegisterFile_write_readback_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_write_readback_seq)
    function new(string name = "RegisterFile_write_readback_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        for (int addr = 1; addr < 32; addr++) begin
            // write
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     == local::addr;
                    rs1    == local::addr;
                    rs2    == local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
            // read back same address on both ports — triggers p_write_then_read1/2
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 0;
                    rs1    == local::addr;
                    rs2    == local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

//-------------------------------------------------------------
// Directed: walk rs1/rs2/rd across every address, ports offset by one
//-------------------------------------------------------------
class RegisterFile_walk_addr_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_walk_addr_seq)
    function new(string name = "RegisterFile_walk_addr_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        for (int addr = 0; addr < 32; addr++) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    rs1 == local::addr;
                    rs2 == (local::addr + 1) % 32;
                    rd  == local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

// ----------------------------------------------------------------
// NEW: Assert coverage — fires p_write_then_read1 and p_write_then_read2
// Transaction N:  reg_wr=1, rd=A, rs1=A, rs2=A  (write with addr match)
// Transaction N+1: reg_wr=0, rs1=A, rs2=A        (read — assertion samples $past(wd))
// This ensures BOTH assertion pass-bins get hit.
// ----------------------------------------------------------------
class RegisterFile_assert_readback_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_assert_readback_seq)
    function new(string name = "RegisterFile_assert_readback_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        // Cover rs1-match case: rd==rs1, rs2 different
        for (int addr = 1; addr < 32; addr++) begin
            // Write: rd=addr, rs1=addr (same), rs2=addr (same)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     == local::addr;
                    rs1    == local::addr;
                    rs2    == local::addr;
                    // Force wd to non-zero so rd1/rd2 visibly change
                    wd     != 0;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
            // Next cycle: keep rs1=addr, rs2=addr so |=> fires on both assertions
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 0;
                    rs1    == local::addr;
                    rs2    == local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
        // Cover rs1-only match: rd==rs1, rs2 != rd
        for (int addr = 1; addr < 32; addr++) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     == local::addr;
                    rs1    == local::addr;
                    rs2    != local::addr;
                    wd     != 0;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 0;
                    rs1    == local::addr;
                    rs2    != local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
        // Cover rs2-only match: rd==rs2, rs1 != rd
        for (int addr = 1; addr < 32; addr++) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     == local::addr;
                    rs2    == local::addr;
                    rs1    != local::addr;
                    wd     != 0;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 0;
                    rs2    == local::addr;
                    rs1    != local::addr;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

// ----------------------------------------------------------------
// NEW: Toggle coverage for wd — walk every bit of wd 0→1 and 1→0
// ----------------------------------------------------------------
class RegisterFile_wd_toggle_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_wd_toggle_seq)
    function new(string name = "RegisterFile_wd_toggle_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        // Write with each single bit set, then clear it
        for (int b = 0; b < 32; b++) begin
            // Set bit b
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    wd     == (32'h1 << b);
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
            // Clear bit b (write 0)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    wd     == 32'h0;
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
        // Also walk all-ones to all-zeros
        req = RegisterFile_seq_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with {
                reg_wr == 1;
                rd     inside {[1:31]};
                wd     == 32'hFFFF_FFFF;
            })
            `uvm_error("RANDFAIL", "Randomization failed")
        finish_item(req);
        req = RegisterFile_seq_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with {
                reg_wr == 1;
                rd     inside {[1:31]};
                wd     == 32'h0000_0000;
            })
            `uvm_error("RANDFAIL", "Randomization failed")
        finish_item(req);
    endtask
endclass

// ----------------------------------------------------------------
// NEW: Cross coverage — all 8 bins of cx_write_then_readback
// Covers: wr=1 with {same_rs1_rd, same_rs2_rd} = {00,01,10,11}
// ----------------------------------------------------------------
class RegisterFile_cross_coverage_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_cross_coverage_seq)
    function new(string name = "RegisterFile_cross_coverage_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        repeat (10) begin
            // wr=1, rs1==rd, rs2==rd  (same_rs1_rd=1, same_rs2_rd=1)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    rs1    == rd;
                    rs2    == rd;
                })
                `uvm_error("RANDFAIL","rand failed")
            finish_item(req);

            // wr=1, rs1==rd, rs2!=rd  (same_rs1_rd=1, same_rs2_rd=0)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    rs1    == rd;
                    rs2    != rd;
                })
                `uvm_error("RANDFAIL","rand failed")
            finish_item(req);

            // wr=1, rs1!=rd, rs2==rd  (same_rs1_rd=0, same_rs2_rd=1)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    rs1    != rd;
                    rs2    == rd;
                })
                `uvm_error("RANDFAIL","rand failed")
            finish_item(req);

            // wr=1, rs1!=rd, rs2!=rd  (same_rs1_rd=0, same_rs2_rd=0)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 1;
                    rd     inside {[1:31]};
                    rs1    != rd;
                    rs2    != rd;
                })
                `uvm_error("RANDFAIL","rand failed")
            finish_item(req);

            // wr=0, rs1==rs2  (same_rs1_rd varies, same_rs2_rd varies)
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    reg_wr == 0;
                    rs1    == rs2;
                })
                `uvm_error("RANDFAIL","rand failed")
            finish_item(req);
        end
    endtask
endclass

//=====================================================================
// EXTRA SEQUENCES (all use the send() helper from the base sequence)
//=====================================================================

// ----------------------------------------------------------------
// Back-to-back overwrite: write A, write B to the same register on the
// very next cycle, then read. Last write must win.
// ----------------------------------------------------------------
class RegisterFile_overwrite_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_overwrite_seq)
    function new(string name = "RegisterFile_overwrite_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++) begin
            send(1, addr, addr, addr, 32'h1111_0000 | addr); // first write
            send(1, addr, addr, addr, 32'h2222_0000 | addr); // overwrite next cycle
            send(0, addr, addr, 0,    32'h0);                // read: must see 2222_xxxx
        end
    endtask
endclass

// ----------------------------------------------------------------
// reg_wr=0 with a valid rd and a different wd must NOT modify the
// register, and must not pass wd through to rd1/rd2.
// ----------------------------------------------------------------
class RegisterFile_write_disable_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_write_disable_seq)
    function new(string name = "RegisterFile_write_disable_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++) begin
            send(1, addr, addr, addr, 32'hCAFE_0000 | addr); // establish value
            send(0, addr, addr, addr, 32'hFFFF_FFFF);        // wr=0, rd==addr, wd differs
            send(0, addr, addr, addr, 32'h0000_0000);        // value must be intact
        end
    endtask
endclass

// ----------------------------------------------------------------
// x0 write protection: write non-zero data to x0 on several patterns,
// read x0 on both ports, and check other registers are undisturbed.
// ----------------------------------------------------------------
class RegisterFile_x0_write_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_x0_write_seq)
    function new(string name = "RegisterFile_x0_write_seq");
        super.new(name);
    endfunction
    task body();
        bit [31:0] pats[4] = '{32'hFFFF_FFFF, 32'hAAAA_AAAA, 32'h5555_5555, 32'h0000_0001};
        foreach (pats[p]) begin
            send(1, 0, 0, 0, pats[p]);   // write x0, read x0 on both ports
            send(0, 0, 0, 0, 32'h0);     // next cycle: still zero on both ports
        end
        // x0 write must not disturb neighbouring registers
        send(1, 1, 1, 1, 32'h1234_5678);       // x1 = 0x12345678
        send(1, 1, 2, 0, 32'hFFFF_FFFF);       // write x0, read x1/x2
        send(0, 0, 1, 0, 32'h0);               // x0 reads 0, x1 intact
        // x0 on rs2 only, x0 write in flight
        send(1, 1, 0, 0, 32'hDEAD_BEEF);
        send(0, 1, 0, 0, 32'h0);
    endtask
endclass

// ----------------------------------------------------------------
// Read-during-write: a read in the same cycle as a write to the same
// address returns the OLD value; the new value shows up next cycle.
// Checked for rs1-only, rs2-only and both-ports match.
// ----------------------------------------------------------------
class RegisterFile_read_during_write_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_read_during_write_seq)
    function new(string name = "RegisterFile_read_during_write_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++) begin
            send(1, addr, addr, addr, 32'h01D0_0000 | addr); // preload (old value)
            // both ports match rd
            send(1, addr, addr, addr, 32'h0E70_0000 | addr);
            send(0, addr, addr, 0,    32'h0);
            // rs1 only
            send(1, addr, (addr+1)%32, addr, 32'h0E71_0000 | addr);
            send(0, addr, (addr+1)%32, 0,    32'h0);
            // rs2 only
            send(1, (addr+1)%32, addr, addr, 32'h0E72_0000 | addr);
            send(0, (addr+1)%32, addr, 0,    32'h0);
        end
    endtask
endclass

// ----------------------------------------------------------------
// Data-pattern integrity: for each pattern write all 31 registers,
// then read them back on both ports with the ports offset by 16.
// ----------------------------------------------------------------
class RegisterFile_data_pattern_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_data_pattern_seq)
    function new(string name = "RegisterFile_data_pattern_seq");
        super.new(name);
    endfunction
    task body();
        bit [31:0] pats[8] = '{32'hAAAA_AAAA, 32'h5555_5555, 32'hFFFF_FFFF, 32'h0000_0000,
                               32'h8000_0000, 32'h7FFF_FFFF, 32'h0000_0001, 32'hDEAD_BEEF};
        foreach (pats[p]) begin
            for (int addr = 1; addr < 32; addr++)
                send(1, 0, 0, addr, pats[p]);
            for (int addr = 0; addr < 32; addr++)
                send(0, addr, (addr+16)%32, 0, 32'h0);
        end
    endtask
endclass

// ----------------------------------------------------------------
// Register isolation: unique value per register, read all back, then
// change ONE register and confirm every other register is unchanged.
// ----------------------------------------------------------------
class RegisterFile_isolation_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_isolation_seq)
    function new(string name = "RegisterFile_isolation_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++)
            send(1, 0, 0, addr, uniq(addr));
        for (int addr = 0; addr < 32; addr++)
            send(0, addr, 31-addr, 0, 32'h0);
        // disturb a single register, then re-read everything
        send(1, 14, 16, 15, 32'hFFFF_FFFF);
        for (int addr = 0; addr < 32; addr++)
            send(0, addr, 31-addr, 0, 32'h0);
    endtask
endclass

// ----------------------------------------------------------------
// All 32 x 32 (rs1, rs2) pairs read back-to-back after a unique preload.
// Exercises port independence and rs1==rs2 hit/miss.
// ----------------------------------------------------------------
class RegisterFile_all_pairs_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_all_pairs_seq)
    function new(string name = "RegisterFile_all_pairs_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++)
            send(1, 0, 0, addr, 32'h9E37_79B9 * addr);
        for (int a = 0; a < 32; a++)
            for (int b = 0; b < 32; b++)
                send(0, a, b, 0, 32'h0);
    endtask
endclass

// ----------------------------------------------------------------
// Back-to-back write chain: every cycle writes the next register while
// reading the one written on the previous cycle (ascending, descending,
// and a wrap-around pass that includes x0).
// ----------------------------------------------------------------
class RegisterFile_write_chain_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_write_chain_seq)
    function new(string name = "RegisterFile_write_chain_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 31; addr++)
            send(1, addr, addr+1, addr+1, 32'hC4A1_0000 | addr);
        for (int addr = 31; addr > 1; addr--)
            send(1, addr, addr-1, addr-1, 32'hD0E5_0000 | addr);
        for (int addr = 0; addr < 32; addr++)
            send(1, addr, (addr+1)%32, (addr+1)%32, 32'hAB1E_0000 | addr);
        send(0, 31, 0, 0, 32'h0); // final read-out
    endtask
endclass

// ----------------------------------------------------------------
// Hazard-heavy random: addresses confined to [0:max_addr] so rs1/rs2/rd
// collide constantly; writes weighted 70/30.
// ----------------------------------------------------------------
class RegisterFile_hazard_random_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_hazard_random_seq)
    rand int unsigned num_items = 1000;
    int unsigned      max_addr  = 3;
    function new(string name = "RegisterFile_hazard_random_seq");
        super.new(name);
    endfunction
    task body();
        RegisterFile_seq_item req;
        repeat (num_items) begin
            req = RegisterFile_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                    rs1 <= local::max_addr;
                    rs2 <= local::max_addr;
                    rd  <= local::max_addr;
                    reg_wr dist {1 := 70, 0 := 30};
                })
                `uvm_error("RANDFAIL", "Randomization failed")
            finish_item(req);
        end
    endtask
endclass

//-------------------------------------------------------------
// Fill x1..x31 with unique non-zero values (used by the reset test)
//-------------------------------------------------------------
class RegisterFile_fill_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_fill_seq)
    function new(string name = "RegisterFile_fill_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 1; addr < 32; addr++)
            send(1, 0, 0, addr, uniq(addr) | 32'h0000_0001);
    endtask
endclass

//-------------------------------------------------------------
// Read every register on both ports (ports offset by 16)
//-------------------------------------------------------------
class RegisterFile_read_all_seq extends RegisterFile_base_seq;
    `uvm_object_utils(RegisterFile_read_all_seq)
    function new(string name = "RegisterFile_read_all_seq");
        super.new(name);
    endfunction
    task body();
        for (int addr = 0; addr < 32; addr++)
            send(0, addr, (addr+16)%32, 0, 32'h0);
    endtask
endclass
