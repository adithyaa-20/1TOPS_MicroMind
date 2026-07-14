//=============================================================
// DataBus_seq_item.sv
// Single-agent transaction: drives both the CPU/request side
// (mem_r/mem_wr/funct3/alu_result/rd2) and the AXI4-Lite
// subordinate side (arready/rdata/rresp/rvalid, awready/wready/
// bresp/bvalid) plus per-item AXI handshake latency knobs and
// illegal-state / reset control fields.
//=============================================================

`ifndef DATABUS_SEQ_ITEM_SV
`define DATABUS_SEQ_ITEM_SV

typedef enum {
    OP_READ,          // drive a load request
    OP_WRITE,         // drive a store request
    OP_BOTH,          // drive mem_r and mem_wr together (TC_DIR_14)
    OP_NONE,          // idle cycle, no request
    OP_RAW_TOGGLE,    // unconstrained per-cycle toggle, no handshake wait (TC_RAND_02)
    OP_ASYNC_RESET,   // pulse rst_n low asynchronously mid-transaction (TC_DIR_16)
    OP_FORCE_STATE    // force the internal FSM state to an illegal encoding (TC_DIR_17 / TC_ILL_03)
} databus_op_e;

//-------------------------------------------------------------
// Main stimulus item
//-------------------------------------------------------------
class DataBus_seq_item extends uvm_sequence_item;

    rand databus_op_e op_type;

    //--------------------------------------------------
    // Request-side fields
    //--------------------------------------------------
    rand bit        mem_r;
    rand bit        mem_wr;
    rand bit [2:0]  funct3;
    rand bit [31:0] alu_result;
    rand bit [31:0] rd2;

    //--------------------------------------------------
    // AXI subordinate: read side
    //--------------------------------------------------
    rand bit [31:0]    axi_rdata;
    rand bit [1:0]      axi_rresp;
    rand int unsigned   ar_latency;   // cycles until arready asserted
    rand int unsigned   r_latency;    // cycles after arvalid until rvalid asserted
    rand bit            never_ack_ar; // TC_ILL_04: never assert arready
    rand bit            ar_ready_early; // assert arready BEFORE arvalid rises (cond coverage)

    //--------------------------------------------------
    // AXI subordinate: write side
    //--------------------------------------------------
    rand bit [1:0]      axi_bresp;
    rand int unsigned   aw_latency;
    rand int unsigned   w_latency;
    rand int unsigned   b_latency;
    rand bit            w_before_aw;  // ordering hint when latencies would tie
    rand bit            never_ack_w;  // TC_ILL_05: never assert wready
    rand bit            aw_ready_early; // assert awready BEFORE awvalid rises (cond coverage)
    rand bit            w_ready_early;  // assert wready BEFORE wvalid rises (cond coverage)

    //--------------------------------------------------
    // Illegal-state force controls (OP_FORCE_STATE)
    //--------------------------------------------------
    rand bit [2:0]      force_state_value;
    rand int unsigned   force_state_cycles;

    //--------------------------------------------------
    // Async reset controls (OP_ASYNC_RESET)
    //--------------------------------------------------
    rand int unsigned   reset_assert_cycles;

    `uvm_object_utils_begin(DataBus_seq_item)
        `uvm_field_enum(databus_op_e, op_type, UVM_ALL_ON)
        `uvm_field_int(mem_r,               UVM_ALL_ON)
        `uvm_field_int(mem_wr,              UVM_ALL_ON)
        `uvm_field_int(funct3,              UVM_ALL_ON)
        `uvm_field_int(alu_result,          UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(rd2,                 UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(axi_rdata,           UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(axi_rresp,           UVM_ALL_ON)
        `uvm_field_int(ar_latency,          UVM_ALL_ON)
        `uvm_field_int(r_latency,           UVM_ALL_ON)
        `uvm_field_int(never_ack_ar,        UVM_ALL_ON)
        `uvm_field_int(ar_ready_early,      UVM_ALL_ON)
        `uvm_field_int(axi_bresp,           UVM_ALL_ON)
        `uvm_field_int(aw_latency,          UVM_ALL_ON)
        `uvm_field_int(w_latency,           UVM_ALL_ON)
        `uvm_field_int(b_latency,           UVM_ALL_ON)
        `uvm_field_int(w_before_aw,         UVM_ALL_ON)
        `uvm_field_int(never_ack_w,         UVM_ALL_ON)
        `uvm_field_int(aw_ready_early,      UVM_ALL_ON)
        `uvm_field_int(w_ready_early,       UVM_ALL_ON)
        `uvm_field_int(force_state_value,   UVM_ALL_ON)
        `uvm_field_int(force_state_cycles,  UVM_ALL_ON)
        `uvm_field_int(reset_assert_cycles, UVM_ALL_ON)
    `uvm_object_utils_end

    //--------------------------------------------------
    // op_type -> mem_r/mem_wr wiring
    //--------------------------------------------------
    constraint c_req_from_op {
        (op_type == OP_READ)  -> (mem_r == 1 && mem_wr == 0);
        (op_type == OP_WRITE) -> (mem_r == 0 && mem_wr == 1);
        (op_type == OP_BOTH)  -> (mem_r == 1 && mem_wr == 1);
        (op_type == OP_NONE)  -> (mem_r == 0 && mem_wr == 0);
    }

    // Only the 5 legal RISC-V load/store funct3 encodings by default;
    // sequences that want the illegal 3'b011 do so by relaxing this
    // constraint explicitly (see raw-toggle random sequence).
    constraint c_funct3_legal {
        soft funct3 inside {3'b000, 3'b001, 3'b010, 3'b100, 3'b101};
    }

    constraint c_latency_range {
        soft ar_latency inside {[0:10]};
        soft r_latency  inside {[0:10]};
        soft aw_latency inside {[0:10]};
        soft w_latency  inside {[0:10]};
        soft b_latency  inside {[0:10]};
    }

    constraint c_never_ack_default {
        soft never_ack_ar == 0;
        soft never_ack_w  == 0;
    }

    constraint c_ready_early_default {
        soft ar_ready_early == 0;
        soft aw_ready_early == 0;
        soft w_ready_early  == 0;
    }

    constraint c_resp_dist {
        soft axi_rresp dist {2'b00 := 90, 2'b01 := 3, 2'b10 := 4, 2'b11 := 3};
        soft axi_bresp dist {2'b00 := 90, 2'b01 := 3, 2'b10 := 4, 2'b11 := 3};
    }

    constraint c_force_state_range {
        soft force_state_value inside {3'd6, 3'd7};
        soft force_state_cycles inside {[1:2]};
    }

    constraint c_reset_range {
        soft reset_assert_cycles inside {[1:3]};
    }

    function new(string name = "DataBus_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "op=%s mem_r=%0b mem_wr=%0b funct3=%03b addr=0x%08h rd2=0x%08h rresp=%0b bresp=%0b ar_lat=%0d r_lat=%0d aw_lat=%0d w_lat=%0d b_lat=%0d ar_early=%0b aw_early=%0b w_early=%0b",
            op_type.name(), mem_r, mem_wr, funct3, alu_result, rd2,
            axi_rresp, axi_bresp, ar_latency, r_latency, aw_latency, w_latency, b_latency,
            ar_ready_early, aw_ready_early, w_ready_early);
    endfunction

endclass

//-------------------------------------------------------------
// Completed-transaction record built by the monitor and sent to
// the scoreboard / coverage collector. One instance == one fully
// resolved load or store (or a FAULT-diverted misaligned access).
//-------------------------------------------------------------
class DataBus_mon_txn extends uvm_sequence_item;

    // Request context, captured on the IDLE cycle the request was accepted
    bit        mem_r;
    bit        mem_wr;
    bit        mem_r_and_wr;   // both asserted simultaneously (F18)
    bit [2:0]  funct3;
    bit [31:0] alu_result;
    bit [31:0] rd2;

    bit        went_to_fault;  // misaligned access diverted to FAULT

    // AXI address-phase capture
    bit [31:0] axi_araddr;
    bit [31:0] axi_awaddr;
    bit [31:0] axi_wdata;
    bit [3:0]  axi_wstrb;

    // AXI response-phase capture
    bit [1:0]  axi_rresp;
    bit [1:0]  axi_bresp;
    bit [31:0] axi_rdata_captured;

    // AW/W ordering observed (for CG05)
    bit        aw_completed_first;
    bit        w_completed_first;
    bit        aw_w_same_cycle;

    // DUT outputs actually observed at completion
    bit [31:0] load_data;
    bit        load_fault;
    bit        store_fault;

    `uvm_object_utils_begin(DataBus_mon_txn)
        `uvm_field_int(mem_r,               UVM_ALL_ON)
        `uvm_field_int(mem_wr,              UVM_ALL_ON)
        `uvm_field_int(mem_r_and_wr,        UVM_ALL_ON)
        `uvm_field_int(funct3,              UVM_ALL_ON)
        `uvm_field_int(alu_result,          UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(rd2,                 UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(went_to_fault,       UVM_ALL_ON)
        `uvm_field_int(axi_araddr,          UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(axi_awaddr,          UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(axi_wdata,           UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(axi_wstrb,           UVM_ALL_ON)
        `uvm_field_int(axi_rresp,           UVM_ALL_ON)
        `uvm_field_int(axi_bresp,           UVM_ALL_ON)
        `uvm_field_int(axi_rdata_captured,  UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(aw_completed_first,  UVM_ALL_ON)
        `uvm_field_int(w_completed_first,   UVM_ALL_ON)
        `uvm_field_int(aw_w_same_cycle,     UVM_ALL_ON)
        `uvm_field_int(load_data,           UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(load_fault,          UVM_ALL_ON)
        `uvm_field_int(store_fault,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "DataBus_mon_txn");
        super.new(name);
    endfunction

endclass

`endif // DATABUS_SEQ_ITEM_SV
