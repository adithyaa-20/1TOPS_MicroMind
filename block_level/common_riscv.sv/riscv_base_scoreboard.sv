`ifndef RISCV_BASE_SCOREBOARD_SV
`define RISCV_BASE_SCOREBOARD_SV

// ============================================================
// FILE    : riscv_base_scoreboard.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base scoreboard — queue management, comparison
//           logic, and report generation shared by ALL blocks
//           Each block ONLY overrides golden_model() function
//
// FLOW:
//   monitor.ap_port.write(tx)
//       → write() pushes tx into txQ
//       → run_phase pops tx, calls golden_model(tx)
//       → check_result() compares actual vs expected
//       → report_phase() prints final summary
// ============================================================

class riscv_base_scoreboard #(
    type REQ = riscv_base_seq_item
) extends uvm_scoreboard;

    // Analysis imp port — receives from monitor
    uvm_analysis_imp #(REQ, riscv_base_scoreboard #(REQ)) ap_imp;

    // Transaction queue — decouples write() from processing
    REQ txQ[$];

    // Statistics — common to ALL 20 scoreboards
    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned total_count;
    int unsigned skip_count;   // X/Z or undefined transactions

    `uvm_component_param_utils(riscv_base_scoreboard #(REQ))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        pass_count  = 0;
        fail_count  = 0;
        total_count = 0;
        skip_count  = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create ap_imp ONCE here
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        `uvm_info("BASE_SBD",
            $sformatf("Scoreboard %s ready", get_full_name()),
            UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — called automatically by monitor's ap_port.write()
    // Push received transaction into queue
    // Identical for ALL 20 scoreboards
    // ─────────────────────────────────────────────────────────
    function void write(REQ t);
        REQ tx;
        $cast(tx, t);
        txQ.push_back(tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — process queue, run golden model, check
    // Identical for ALL 20 scoreboards
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        REQ tx;
        forever begin
            // Wait until a transaction arrives in queue
            wait(txQ.size() != 0);
            tx = txQ.pop_front();

            // Skip if undefined trans_type
            if (tx.trans_type == "UNDEFINED") begin
                skip_count++;
                continue;
            end

            // Compute expected using block's golden model
            // This is the ONLY function that changes per block
            tx.expected = golden_model(tx);

            // Compare actual vs expected
            check_result(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // GOLDEN_MODEL — MUST be overridden by every block SBD
    // Implements the reference model for that block
    //
    // Example for ext_scoreboard:
    //   function bit [31:0] golden_model(ext_seq_item tx);
    //       case(tx.imm_src)
    //           `I_TYPE: return {{20{tx.imm[24]}}, tx.imm[24:13]};
    //           `S_TYPE: return {{20{tx.imm[24]}},
    //                            tx.imm[24:18], tx.imm[4:0]};
    //           ...
    //       endcase
    //   endfunction
    // ─────────────────────────────────────────────────────────
    virtual function bit [`DATA_WIDTH-1:0] golden_model(REQ tx);
        `uvm_fatal("BASE_SBD",
            "golden_model() MUST be overridden in block scoreboard")
        return 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_RESULT — compare actual vs expected
    // Identical for ALL 20 scoreboards
    // ─────────────────────────────────────────────────────────
    function void check_result(REQ tx);
        total_count++;

        if (tx.actual === tx.expected) begin
            // === checks X/Z as well
            pass_count++;
            tx.pass = 1;
            `uvm_info("SBD_PASS",
                $sformatf("PASS | tx#%0d [%s] | actual=0x%08h expected=0x%08h",
                tx.trans_id, tx.trans_type,
                tx.actual, tx.expected), UVM_MEDIUM)
        end
        else begin
            fail_count++;
            tx.pass = 0;
            `uvm_error("SBD_FAIL",
                $sformatf("FAIL | tx#%0d [%s] | actual=0x%08h expected=0x%08h",
                tx.trans_id, tx.trans_type,
                tx.actual, tx.expected))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — final summary
    // Identical format for ALL 20 scoreboards
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        string result_str;
        result_str = (fail_count == 0) ? "PASSED" : "FAILED";

        `uvm_info("SBD_REPORT", $sformatf(
            "\n========================================\
             \n  SCOREBOARD REPORT : %s\
             \n  Block             : %s\
             \n----------------------------------------\
             \n  Total Transactions: %0d\
             \n  PASS              : %0d\
             \n  FAIL              : %0d\
             \n  SKIPPED           : %0d\
             \n========================================",
            result_str,
            get_parent().get_full_name(),
            total_count,
            pass_count,
            fail_count,
            skip_count
        ), UVM_LOW)
    endfunction

endclass

`endif // RISCV_BASE_SCOREBOARD_SV
