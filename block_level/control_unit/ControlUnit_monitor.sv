`ifndef CU_MONITOR_SV
`define CU_MONITOR_SV

// ============================================================
// FILE    : cu_monitor.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Passively observes all DUT inputs and outputs
//           on every clock edge. Packages captured values
//           into a cu_seq_item and broadcasts via ap_port
//           to the scoreboard and coverage collector.
//
//  Overrides:
//    sample_signals() — samples mon_cb, populates all dut_*
//                       fields of cu_seq_item, sets trans_type
// ============================================================

class cu_monitor extends riscv_base_monitor #(cu_seq_item);

    `uvm_component_utils(cu_monitor)

    // Virtual interface handle — set in build_phase
    virtual cu_if vif;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "cu_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — retrieve virtual interface
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual cu_if)::get(
                this, "", "cu_vif", vif))
            `uvm_fatal("CU_MON",
                "Virtual interface cu_vif not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // SAMPLE_SIGNALS — capture DUT I/O into transaction
    // Called every cycle by the base class run_phase loop.
    // All DUT outputs are recorded for scoreboard comparison.
    // ─────────────────────────────────────────────────────────
    virtual task sample_signals(cu_seq_item tx);
        // Synchronise to monitor clocking block
        @(vif.mon_cb);

        // ── Inputs ────────────────────────────────────────────
        tx.cu_op_code    = vif.mon_cb.op_code;
        tx.cu_fn_3       = vif.mon_cb.fn_3;
        tx.cu_fn_7       = vif.mon_cb.fn_7;

        // ── DUT Outputs ───────────────────────────────────────
        tx.dut_op_code_id = vif.mon_cb.op_code_id;
        tx.dut_fn_3_id    = vif.mon_cb.fn_3_id;
        tx.dut_result_src = vif.mon_cb.result_src;
        tx.dut_mem_wr     = vif.mon_cb.mem_wr;
        tx.dut_mem_r      = vif.mon_cb.mem_r;
        tx.dut_alu_ctrl   = vif.mon_cb.alu_ctrl;
        tx.dut_alu_src    = vif.mon_cb.alu_src;
        tx.dut_reg_wr     = vif.mon_cb.reg_wr;
        tx.dut_use_rs1    = vif.mon_cb.use_rs1;
        tx.dut_use_rs2    = vif.mon_cb.use_rs2;
        tx.dut_imm_src    = vif.mon_cb.imm_src;

        // ── Populate base-class 'actual' field for base SBD ──
        tx.actual         = {26'd0, tx.dut_alu_ctrl};

        // ── Transaction type label ────────────────────────────
        tx.trans_type = derive_trans_type(tx.cu_op_code, tx.cu_fn_3, tx.cu_fn_7);

        `uvm_info("CU_MON",
            $sformatf("Sampled op_code=7'h%02h fn_3=%0h fn_7=7'h%02h → alu_ctrl=0x%02h",
                tx.cu_op_code, tx.cu_fn_3, tx.cu_fn_7, tx.dut_alu_ctrl),
            UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DERIVE_TRANS_TYPE — human-readable label from inputs
    // Used in scoreboard error messages and coverage tags
    // ─────────────────────────────────────────────────────────
    function string derive_trans_type(
        input bit [6:0] opc,
        input bit [2:0] f3,
        input bit [6:0] f7
    );
        case (opc)
            `OPCODE_RTYPE: begin
                if (f7 == `FUNCT7_MEXT) return "MEXT";
                else                    return "RTYPE";
            end
            `OPCODE_ITYPE:  return "ITYPE";
            `OPCODE_LTYPE:  return "LOAD";
            `OPCODE_STYPE:  return "STORE";
            `OPCODE_BTYPE:  return "BRANCH";
            `OPCODE_JAL:    return "JAL";
            `OPCODE_JALR:   return "JALR";
            `OPCODE_LUI:    return "LUI";
            `OPCODE_AUIPC:  return "AUIPC";
            `OPCODE_FENCE:  return "FENCE";
            `OPCODE_SYSTEM: begin
                case (f3)
                    3'b000:                  return "SYSTEM";      // ecall/ebreak/mret
                    3'b001, 3'b010, 3'b011,
                    3'b101, 3'b110, 3'b111:  return "CSR";
                    default:                 return "SYSTEM_RSVD"; // fn_3 = 4
                endcase
            end
            default:        return "ILLEGAL";
        endcase
    endfunction

endclass : cu_monitor

`endif // CU_MONITOR_SV
