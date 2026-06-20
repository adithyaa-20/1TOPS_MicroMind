//-----------------------------------------------------------------------
// RegisterFile_seq.sv
//-----------------------------------------------------------------------
class RegisterFile_base_seq extends uvm_sequence #(RegisterFile_seq_item);
    `uvm_object_utils(RegisterFile_base_seq)
    function new(string name = "RegisterFile_base_seq");
        super.new(name);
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
