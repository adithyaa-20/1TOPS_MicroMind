//=====================================================================
// ExecuteStage_seq_item
//
// Contains all transaction classes for this testbench:
//   - ex_seq_item      : Agent 1 stimulus item (pipeline inputs)
//   - ex_out_txn        : Agent 1 monitor output (inputs+outputs/cycle)
//   - ex_axi_seq_item   : Agent 2 (AXI4-Lite responder) config item
//   - ex_axi_out_txn    : Agent 2 completed-transaction record
//
// CHANGE (this revision): ex_out_txn gets a new branch_taken_o field to
// carry ExecuteStage's new branch_taken_o output from the monitor
// through to the scoreboard/coverage. See ExecuteStage_if.sv and
// ExecuteStage_monitor.sv for the corresponding signal/capture changes.
//=====================================================================

class ex_seq_item extends uvm_sequence_item;

    // ---- legal-encoding pools, populated by the test/env from the
    //      real header.vh macros once they are known to the TB. Kept
    //      as class-static so every seq_item / constraint can see them
    //      without needing header.vh's numeric values compiled into
    //      this file directly. ----
    static bit [OPCODE_WIDTH-1:0]     legal_opcodes[$];
    static bit [ALU_CTRL_WIDTH-1:0]   legal_alu_ctrl[$];
    static bit [RESULT_SRC_WIDTH-1:0] legal_result_src[$];

    rand bit [OPCODE_WIDTH-1:0]     op_code_ie;
    rand bit [FUNCT3_WIDTH-1:0]     fn_3_ie;
    rand bit                        mem_wr_ie;
    rand bit                        mem_r_ie;
    rand bit                        alu_src_ie;
    rand bit [ALU_CTRL_WIDTH-1:0]   alu_ctrl_ie;
    rand bit [RESULT_SRC_WIDTH-1:0] result_src_ie;
    rand bit [DATA_WIDTH-1:0]       rd_1_ie;
    rand bit [DATA_WIDTH-1:0]       rd_2_ie;
    rand bit [PC_WIDTH-1:0]         pc_out_ie;
    rand bit [DATA_WIDTH-1:0]       imm_ex_ie;
    rand bit [PC_WIDTH-1:0]         pc_next_ie;
    rand bit                        inst_decoder_mret;
    rand bit                        trap_taken;
    rand bit                        fw_1;
    rand bit                        fw_2;
    rand bit [DATA_WIDTH-1:0]       csr_rdata;

    // Bias knobs used by TC-CR-03 / TC-COR-01 (operand boundary bias)
    rand bit operand_boundary_biased;
    bit [DATA_WIDTH-1:0] boundary_vals[5] = '{
        32'h0000_0000, 32'h0000_0001, 32'hFFFF_FFFF,
        32'h7FFF_FFFF, 32'h8000_0000
    };

    `uvm_object_utils_begin(ex_seq_item)
        `uvm_field_int(op_code_ie,        UVM_ALL_ON)
        `uvm_field_int(fn_3_ie,           UVM_ALL_ON)
        `uvm_field_int(mem_wr_ie,         UVM_ALL_ON)
        `uvm_field_int(mem_r_ie,          UVM_ALL_ON)
        `uvm_field_int(alu_src_ie,        UVM_ALL_ON)
        `uvm_field_int(alu_ctrl_ie,       UVM_ALL_ON)
        `uvm_field_int(result_src_ie,     UVM_ALL_ON)
        `uvm_field_int(rd_1_ie,           UVM_ALL_ON)
        `uvm_field_int(rd_2_ie,           UVM_ALL_ON)
        `uvm_field_int(pc_out_ie,         UVM_ALL_ON)
        `uvm_field_int(imm_ex_ie,         UVM_ALL_ON)
        `uvm_field_int(pc_next_ie,        UVM_ALL_ON)
        `uvm_field_int(inst_decoder_mret, UVM_ALL_ON)
        `uvm_field_int(trap_taken,        UVM_ALL_ON)
        `uvm_field_int(fw_1,              UVM_ALL_ON)
        `uvm_field_int(fw_2,              UVM_ALL_ON)
        `uvm_field_int(csr_rdata,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "ex_seq_item");
        super.new(name);
    endfunction

    // ---- constraints -------------------------------------------------

    // TC-RND-01: fully random, no legality constraint beyond field width
    // (this is the default -- all constraints below are soft/off unless
    //  the generating sequence turns them on via constraint_mode()).

    // TC-CR-01: legal-opcode-only stream, weighted by class
    constraint c_legal_opcode_only {
        soft legal_opcodes.size() > 0 -> op_code_ie inside {legal_opcodes};
    }

    constraint c_legal_alu_ctrl_only {
        soft legal_alu_ctrl.size() > 0 -> alu_ctrl_ie inside {legal_alu_ctrl};
    }

    constraint c_legal_result_src_only {
        soft legal_result_src.size() > 0 -> result_src_ie inside {legal_result_src};
    }

    // TC-CR-03 / TC-COR-01: 50% boundary-value bias on operands
    constraint c_operand_boundary_bias {
        soft operand_boundary_biased dist {1 := 1, 0 := 1};
        soft (operand_boundary_biased == 1) -> rd_1_ie inside {boundary_vals};
        soft (operand_boundary_biased == 1) -> rd_2_ie inside {boundary_vals};
        soft (operand_boundary_biased == 1) -> imm_ex_ie inside {boundary_vals};
    }

    function string convert2string();
        return $sformatf(
            "op=%0h f3=%0h mw=%0b mr=%0b asrc=%0b actl=%0h rsrc=%0h rd1=%0h rd2=%0h pc=%0h imm=%0h pcn=%0h mret=%0b trap=%0b fw1=%0b fw2=%0b csr=%0h",
            op_code_ie, fn_3_ie, mem_wr_ie, mem_r_ie, alu_src_ie, alu_ctrl_ie,
            result_src_ie, rd_1_ie, rd_2_ie, pc_out_ie, imm_ex_ie, pc_next_ie,
            inst_decoder_mret, trap_taken, fw_1, fw_2, csr_rdata);
    endfunction

endclass : ex_seq_item


//=====================================================================
// ex_out_txn -- combined input+output snapshot published by the
// ExecuteStage_monitor on every clock edge (Section 3.1/3.3).
//=====================================================================
class ex_out_txn extends uvm_sequence_item;

    // inputs, as sampled this cycle
    bit [OPCODE_WIDTH-1:0]     op_code_ie;
    bit [FUNCT3_WIDTH-1:0]     fn_3_ie;
    bit                        mem_wr_ie;
    bit                        mem_r_ie;
    bit                        alu_src_ie;
    bit [ALU_CTRL_WIDTH-1:0]   alu_ctrl_ie;
    bit [RESULT_SRC_WIDTH-1:0] result_src_ie;
    bit [DATA_WIDTH-1:0]       rd_1_ie;
    bit [DATA_WIDTH-1:0]       rd_2_ie;
    bit [PC_WIDTH-1:0]         pc_out_ie;
    bit [DATA_WIDTH-1:0]       imm_ex_ie;
    bit [PC_WIDTH-1:0]         pc_next_ie;
    bit                        inst_decoder_mret;
    bit                        trap_taken;
    bit                        fw_1;
    bit                        fw_2;
    bit [DATA_WIDTH-1:0]       csr_rdata;

    // outputs, sampled the same cycle
    bit [PC_SRC_WIDTH-1:0]     pc_src;
    bit [PC_WIDTH-1:0]         pc_target_o;
    bit [PC_WIDTH-1:0]         jalr_pc;
    bit                        inst_addr_misaligned;
    bit [DATA_WIDTH-1:0]       load_data;
    bit                        stall_d;
    bit                        load_fault;
    bit                        store_fault;
    bit                        md_busy;
    bit                        md_req;            // NEW: ExecuteStage's md_req output
                                                    // (combinational load-cycle indicator,
                                                    // was sampled into mon_cb but never
                                                    // copied into this transaction object)
    bit                        branch_taken_o;   // NEW: ExecuteStage's new output
    bit [DATA_WIDTH-1:0]       result;
    bit [DATA_WIDTH-1:0]       bad_address;
    bit                        misalign_load;
    bit                        misalign_store;

    longint unsigned            cycle_num;

    `uvm_object_utils(ex_out_txn)

    function new(string name = "ex_out_txn");
        super.new(name);
    endfunction

endclass : ex_out_txn


//=====================================================================
// ex_axi_seq_item -- Agent 2 (AXI4-Lite responder) config item.
// (wait states before asserting *READY / *VALID, response codes, error
// injection per sequence).
//=====================================================================

// Standard AXI4 2-bit response encoding (protocol-defined, not
// project-specific -- OKAY/EXOKAY/SLVERR/DECERR).
typedef enum bit [1:0] {
    AXI_OKAY   = 2'b00,
    AXI_EXOKAY = 2'b01,
    AXI_SLVERR = 2'b10,
    AXI_DECERR = 2'b11
} axi_resp_e;

class ex_axi_seq_item extends uvm_sequence_item;

    // wait states before asserting *READY / *VALID (0 = zero-wait-state)
    rand int unsigned ar_ready_latency;
    rand int unsigned r_valid_latency;
    rand int unsigned aw_ready_latency;
    rand int unsigned w_ready_latency;
    rand int unsigned b_valid_latency;

    rand axi_resp_e rresp;
    rand axi_resp_e bresp;

    // if set, overrides the responder's internal memory model for the
    // read data returned on this transaction
    rand bit               override_rdata;
    rand bit [31:0]        rdata_override;

    // negative-test-only: intentionally violate VALID-stable-until-READY
    // (Section 5.6 TC-ERR-04). Only honored when the responder is
    // explicitly configured for the protocol-violation mode.
    rand bit inject_protocol_violation;

    `uvm_object_utils_begin(ex_axi_seq_item)
        `uvm_field_int(ar_ready_latency, UVM_ALL_ON)
        `uvm_field_int(r_valid_latency,  UVM_ALL_ON)
        `uvm_field_int(aw_ready_latency, UVM_ALL_ON)
        `uvm_field_int(w_ready_latency,  UVM_ALL_ON)
        `uvm_field_int(b_valid_latency,  UVM_ALL_ON)
        `uvm_field_enum(axi_resp_e, rresp, UVM_ALL_ON)
        `uvm_field_enum(axi_resp_e, bresp, UVM_ALL_ON)
        `uvm_field_int(override_rdata,   UVM_ALL_ON)
        `uvm_field_int(rdata_override,   UVM_ALL_ON)
        `uvm_field_int(inject_protocol_violation, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "ex_axi_seq_item");
        super.new(name);
    endfunction

    // TC-RND-02 default: bounded random wait states, mostly OKAY
    constraint c_default_latency {
        soft ar_ready_latency inside {[0:8]};
        soft r_valid_latency  inside {[0:8]};
        soft aw_ready_latency inside {[0:8]};
        soft w_ready_latency  inside {[0:8]};
        soft b_valid_latency  inside {[0:8]};
    }

    constraint c_default_resp {
        soft rresp dist {AXI_OKAY := 90, AXI_SLVERR := 5, AXI_DECERR := 5};
        soft bresp dist {AXI_OKAY := 90, AXI_SLVERR := 5, AXI_DECERR := 5};
    }

    constraint c_no_protocol_violation_by_default {
        soft inject_protocol_violation == 0;
    }

    constraint c_no_rdata_override_by_default {
        soft override_rdata == 0;
    }

endclass : ex_axi_seq_item


//=====================================================================
// ex_axi_out_txn -- reconstructed completed AXI transaction, published
// by ex_axi_monitor for the scoreboard (Section 3.1: axi_lite_monitor).
//=====================================================================
class ex_axi_out_txn extends uvm_sequence_item;
    typedef enum {AXI_TXN_READ, AXI_TXN_WRITE} kind_e;

    kind_e            kind;
    bit [31:0]        addr;
    bit [31:0]        data;      // RDATA for reads, WDATA for writes
    bit [3:0]         wstrb;     // valid for writes
    axi_resp_e        resp;
    int unsigned      wait_states;
    longint unsigned  complete_cycle;

    `uvm_object_utils(ex_axi_out_txn)

    function new(string name = "ex_axi_out_txn");
        super.new(name);
    endfunction
endclass : ex_axi_out_txn
