`ifndef DATABUS_AXI4LITE_SEQ_ITEM_SV
`define DATABUS_AXI4LITE_SEQ_ITEM_SV

`include "header.vh"

// AXI response encodings. AXI_RESP_OKAY comes from header.vh (matches
// the RTL); the other three are standard AXI4 codes not needed by the
// DUT itself but required here to inject SLVERR/DECERR/EXOKAY.
parameter bit [1:0] AXI_OKAY_C   = `AXI_RESP_OKAY;
parameter bit [1:0] AXI_EXOKAY_C = 2'b01;
parameter bit [1:0] AXI_SLVERR_C = 2'b10;
parameter bit [1:0] AXI_DECERR_C = 2'b11;

typedef enum bit [1:0] {AW_FIRST, W_FIRST, SAME_CYCLE} aw_w_order_e;

//=============================================================
// req_transaction : drives mem_r/mem_wr/funct3/alu_result/rd2
//=============================================================
class req_transaction extends uvm_sequence_item;

    rand bit        mem_r;
    rand bit        mem_wr;
    rand bit [2:0]  funct3;
    rand bit [31:0] alu_result;
    rand bit [31:0] rd2;

    // Knobs set by directed sequences before randomize(); not randomized
    // themselves (rand_mode off), just steer the constraints below.
    bit force_misaligned;
    bit force_aligned;

    `uvm_object_utils_begin(req_transaction)
        `uvm_field_int(mem_r,       UVM_ALL_ON)
        `uvm_field_int(mem_wr,      UVM_ALL_ON)
        `uvm_field_int(funct3,      UVM_ALL_ON)
        `uvm_field_int(alu_result,  UVM_ALL_ON)
        `uvm_field_int(rd2,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "req_transaction");
        super.new(name);
    endfunction

    // funct3[1:0]: 00=byte 01=half 1x=word ; funct3[2]: 0=signed 1=unsigned
    constraint c_funct3_dist {
        funct3[1:0] dist { 2'b00 := 3, 2'b01 := 3, 2'b10 := 3, 2'b11 := 1 };
        funct3[2]   dist { 1'b0  := 1, 1'b1  := 1 };
    }

    constraint c_req_type {
        {mem_r, mem_wr} dist { 2'b10 := 45, 2'b01 := 45, 2'b00 := 5, 2'b11 := 5 };
    }

    constraint c_alignment {
        if (force_aligned) {
            (funct3[1:0] == 2'b01) -> alu_result[0]   == 1'b0;
            (funct3[1:0] != 2'b00 && funct3[1:0] != 2'b01) -> alu_result[1:0] == 2'b00;
        }
        if (force_misaligned) {
            (funct3[1:0] == 2'b01) -> alu_result[0] == 1'b1;
            (funct3[1:0] != 2'b00 && funct3[1:0] != 2'b01) -> alu_result[1:0] != 2'b00;
        }
    }

    function void do_copy(uvm_object rhs);
        req_transaction t;
        super.do_copy(rhs);
        if (!$cast(t, rhs)) return;
        mem_r = t.mem_r; mem_wr = t.mem_wr; funct3 = t.funct3;
        alu_result = t.alu_result; rd2 = t.rd2;
        force_misaligned = t.force_misaligned; force_aligned = t.force_aligned;
    endfunction

endclass

//=============================================================
// axi_sd_transaction : configures the AXI4-Lite subordinate BFM
//=============================================================
class axi_sd_transaction extends uvm_sequence_item;

    rand int unsigned ar_ready_delay;
    rand int unsigned r_valid_delay;
    rand bit  [1:0]    rresp;

    rand int unsigned aw_ready_delay;
    rand int unsigned w_ready_delay;
    rand int unsigned b_valid_delay;
    rand bit  [1:0]    bresp;

    rand aw_w_order_e  aw_w_order;

    // when set, the driver never asserts the corresponding ready/valid
    // (TC_ILL_04 / TC_ILL_05 watchdog-only hang scenarios)
    rand bit never_ar_ready;
    rand bit never_w_ready;
    rand bit ar_ready_before_valid;
    rand bit aw_ready_before_valid;
    rand bit w_ready_before_valid;
    rand bit early_rvalid;
    rand bit early_bvalid;

    `uvm_object_utils_begin(axi_sd_transaction)
        `uvm_field_int(ar_ready_delay, UVM_ALL_ON)
        `uvm_field_int(r_valid_delay,  UVM_ALL_ON)
        `uvm_field_int(rresp,          UVM_ALL_ON)
        `uvm_field_int(aw_ready_delay, UVM_ALL_ON)
        `uvm_field_int(w_ready_delay,  UVM_ALL_ON)
        `uvm_field_int(b_valid_delay,  UVM_ALL_ON)
        `uvm_field_int(bresp,          UVM_ALL_ON)
        `uvm_field_enum(aw_w_order_e, aw_w_order, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "axi_sd_transaction");
        super.new(name);
    endfunction

    constraint c_delays {
        ar_ready_delay inside {[0:10]};
        r_valid_delay  inside {[0:10]};
        aw_ready_delay inside {[0:10]};
        w_ready_delay  inside {[0:10]};
        b_valid_delay  inside {[0:10]};
    }

    constraint c_resp {
        rresp dist { AXI_OKAY_C := 90, AXI_SLVERR_C := 5, AXI_DECERR_C := 4, AXI_EXOKAY_C := 1 };
        bresp dist { AXI_OKAY_C := 90, AXI_SLVERR_C := 5, AXI_DECERR_C := 4, AXI_EXOKAY_C := 1 };
    }

    constraint c_never_ready_default {
        soft never_ar_ready == 0;
        soft never_w_ready  == 0;

    }
    constraint c_early_default {
        soft ar_ready_before_valid == 0;
        soft aw_ready_before_valid == 0;
        soft w_ready_before_valid  == 0;
        soft early_rvalid          == 0;
        soft early_bvalid          == 0;
    }
    constraint c_order {
        aw_w_order dist { AW_FIRST := 40, W_FIRST := 40, SAME_CYCLE := 20 };
    }

endclass

//=============================================================
// Monitor items (passive, packaged from sampled interface signals)
//=============================================================
class req_mon_item extends uvm_sequence_item;

    bit        mem_r;
    bit        mem_wr;
    bit [2:0]  funct3;
    bit [31:0] alu_result;
    bit [31:0] rd2;

    bit [31:0] load_data;
    bit        load_fault;
    bit        store_fault;
    bit        misalign_load;
    bit        misalign_store;
    bit        is_complete;  // 0 = issue-time write, 1 = completion-time write

    `uvm_object_utils(req_mon_item)

    function new(string name = "req_mon_item");
        super.new(name);
    endfunction

endclass

class axi_mon_item extends uvm_sequence_item;

    // read side
    bit        r_txn_valid;
    bit [31:0] araddr;
    bit [31:0] rdata;
    bit [1:0]  rresp;

    // write side
    bit        w_txn_valid;
    bit [31:0] awaddr;
    bit [31:0] wdata;
    bit [3:0]  wstrb;
    bit [1:0]  bresp;
    bit        store_fault_bus;
    aw_w_order_e order;
    int unsigned order_latency;

    `uvm_object_utils(axi_mon_item)

    function new(string name = "axi_mon_item");
        super.new(name);
    endfunction

endclass

`endif
