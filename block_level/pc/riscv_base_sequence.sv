`ifndef RISCV_BASE_SEQUENCE_SV
`define RISCV_BASE_SEQUENCE_SV

// ============================================================
// FILE    : riscv_base_sequence.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base sequence — handles objection mechanism
//           ALL block sequences extend this
//           Only body() task changes per block
// ============================================================

class riscv_base_sequence #(
    type REQ = riscv_base_seq_item
) extends uvm_sequence #(REQ);

    // Phase handle for objection control
    uvm_phase starting_phase_h;

    `uvm_object_param_utils(riscv_base_sequence #(REQ))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_sequence");
        super.new(name);
    endfunction

    // ─────────────────────────────────────────────────────────
    // PRE_BODY — runs automatically BEFORE body()
    // Raises objection to keep simulation alive
    // ─────────────────────────────────────────────────────────
    task pre_body();
        starting_phase_h = get_starting_phase();
        if (starting_phase_h != null) begin
            starting_phase_h.raise_objection(this,
                $sformatf("%s raising objection", get_name()));
            `uvm_info("BASE_SEQ",
                $sformatf("Objection RAISED by %s", get_name()),
                UVM_LOW)
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // POST_BODY — runs automatically AFTER body()
    // Drops objection to allow simulation to end cleanly
    // ─────────────────────────────────────────────────────────
    task post_body();
        starting_phase_h = get_starting_phase();
        if (starting_phase_h != null) begin
            starting_phase_h.drop_objection(this,
                $sformatf("%s dropping objection", get_name()));
            `uvm_info("BASE_SEQ",
                $sformatf("Objection DROPPED by %s", get_name()),
                UVM_LOW)
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // BODY — must be overridden by every functional sequence
    // ─────────────────────────────────────────────────────────
    virtual task body();
        `uvm_fatal("BASE_SEQ",
            "body() must be overridden in functional sequence")
    endtask

endclass

// ============================================================
// RESET SEQUENCE — drives NOP/reset stimulus
// Shared across ALL blocks that need a reset sequence
// ============================================================
class riscv_reset_sequence #(
    type REQ = riscv_base_seq_item
) extends riscv_base_sequence #(REQ);

    int unsigned reset_count;

    `uvm_object_param_utils(riscv_reset_sequence #(REQ))

    function new(string name = "riscv_reset_sequence");
        super.new(name);
        reset_count = `RESET_CYCLES;
    endfunction

    task body();
        REQ tx;
        repeat(reset_count) begin
            tx = REQ::type_id::create("tx");
            start_item(tx);
            // Zero out all randomizable fields
            if (!tx.randomize() with {
                instr      == 32'h00000013;  // NOP = ADDI x0,x0,0
                opcode     == `OPC_I_ARITH;
                rd         == 5'd0;
                rs1        == 5'd0;
                rs2        == 5'd0;
                funct3     == 3'b000;
                funct7     == 7'b0000000;
                pc         == `PC_RESET_VECTOR;
            })
                `uvm_fatal("BASE_SEQ","Reset seq randomize failed")
            finish_item(tx);
        end
        `uvm_info("RESET_SEQ",
            $sformatf("Reset sequence done — %0d NOPs sent",
            reset_count), UVM_LOW)
    endtask

endclass

`endif // RISCV_BASE_SEQUENCE_SV
