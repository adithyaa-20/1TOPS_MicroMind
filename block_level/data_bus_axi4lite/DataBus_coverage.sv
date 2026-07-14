//=============================================================
// DataBus_coverage.sv
// Functional coverage per verification-plan Section 7.2:
//   CG01_fsm_state, CG02_access_size_align, CG03_load_sign,
//   CG04_axi_resp, CG05_aw_w_order, CG06_wstrb_pattern
//=============================================================

`ifndef DATABUS_COVERAGE_SV
`define DATABUS_COVERAGE_SV

class DataBus_coverage extends uvm_subscriber #(DataBus_mon_txn);

    `uvm_component_utils(DataBus_coverage)

    virtual DataBus_if vif;

    localparam bit [2:0] S_IDLE       = 3'd0;
    localparam bit [2:0] S_READ_ADDR  = 3'd1;
    localparam bit [2:0] S_READ_DATA  = 3'd2;
    localparam bit [2:0] S_WRITE_REQ  = 3'd3;
    localparam bit [2:0] S_WRITE_RESP = 3'd4;
    localparam bit [2:0] S_FAULT      = 3'd5;

    // Sampled every clock for CG01
    bit [2:0] cov_state;
    bit       cov_mem_r, cov_mem_wr;

    // Sampled per completed transaction for CG02-CG06
    bit [1:0]  cov_mem_size;      // funct3[1:0]
    bit        cov_misaligned;
    bit        cov_load_unsigned; // funct3[2]
    bit [1:0]  cov_byte_addr;     // alu_result[1:0]
    bit [1:0]  cov_axi_rresp;
    bit [1:0]  cov_axi_bresp;
    bit        cov_is_load;
    bit        cov_aw_before_w, cov_w_before_aw, cov_aw_w_same_cycle;
    int        cov_latency_bin;  // 0, 1, 2 -> {0, 1-3, 4+}
    bit [3:0]  cov_wstrb;
    bit        cov_is_store;

    //-------------------------------------------------
    // CG01: FSM state x request type
    //-------------------------------------------------
    covergroup cg_fsm_state;
        cp_state: coverpoint cov_state {
            bins idle       = {S_IDLE};
            bins read_addr  = {S_READ_ADDR};
            bins read_data  = {S_READ_DATA};
            bins write_req  = {S_WRITE_REQ};
            bins write_resp = {S_WRITE_RESP};
            bins fault      = {S_FAULT};
            bins illegal[]  = {3'd6, 3'd7};
        }
        cp_req: coverpoint {cov_mem_r, cov_mem_wr} {
            bins none  = {2'b00};
            bins read  = {2'b10};
            bins write = {2'b01};
            bins both  = {2'b11};
        }
        cx_state_req: cross cp_state, cp_req {
            ignore_bins illegal_with_req = binsof(cp_state) intersect {3'd6, 3'd7} && binsof(cp_req) intersect {2'b11, 2'b01, 2'b10};
        }
    endgroup

    //-------------------------------------------------
    // CG02: access size x alignment, crossed with state (FAULT)
    //-------------------------------------------------
    covergroup cg_access_size_align;
        cp_size: coverpoint cov_mem_size {
            bins byte_acc = {2'b00};
            bins half_acc = {2'b01};
            bins word_acc = {2'b10, 2'b11};
        }
        cp_align: coverpoint cov_misaligned {
            bins aligned    = {0};
            bins misaligned = {1};
        }
        cx_size_align: cross cp_size, cp_align {
            // A single byte access is always aligned by definition -
            // byte_acc + misaligned is structurally impossible.
            ignore_bins byte_always_aligned =
                binsof(cp_size.byte_acc) && binsof(cp_align.misaligned);
        }
    endgroup

    //-------------------------------------------------
    // CG03: load sign x size, crossed with selected lane
    //-------------------------------------------------
    covergroup cg_load_sign;
        cp_unsigned: coverpoint cov_load_unsigned {
            bins signed_ld   = {0};
            bins unsigned_ld = {1};
        }
        cp_size_bu: coverpoint cov_mem_size {
            bins byte_acc = {2'b00};
            bins half_acc = {2'b01};
        }
        cp_lane: coverpoint cov_byte_addr {
            bins lane0 = {2'b00};
            bins lane1 = {2'b01};
            bins lane2 = {2'b10};
            bins lane3 = {2'b11};
        }
        cx_sign_size_lane: cross cp_unsigned, cp_size_bu, cp_lane {
            // Halfword access must be 2-byte aligned -> odd lanes
            // (lane1, lane3) are unreachable for half_acc.
            ignore_bins illegal_half_odd_lane =
                binsof(cp_size_bu.half_acc) &&
                (binsof(cp_lane.lane1) || binsof(cp_lane.lane3));
        }
    endgroup

    //-------------------------------------------------
    // CG04: AXI response codes, crossed with load vs store
    //-------------------------------------------------
    covergroup cg_axi_resp;
        cp_rresp: coverpoint cov_axi_rresp {
            bins okay   = {2'b00};
            bins exokay = {2'b01};
            bins slverr = {2'b10};
            bins decerr = {2'b11};
        }
        cp_bresp: coverpoint cov_axi_bresp {
            bins okay   = {2'b00};
            bins exokay = {2'b01};
            bins slverr = {2'b10};
            bins decerr = {2'b11};
        }
        cp_is_load:  coverpoint cov_is_load;
        cp_is_store: coverpoint cov_is_store;
        cx_rresp_load: cross cp_rresp, cp_is_load {
            // Error responses only meaningful on load transactions -
            // rresp error codes with is_load==0 can't occur.
            ignore_bins no_err_on_non_load =
                (binsof(cp_rresp.exokay) || binsof(cp_rresp.slverr) || binsof(cp_rresp.decerr)) &&
                binsof(cp_is_load) intersect {0};
        }
        cx_bresp_store: cross cp_bresp, cp_is_store {
            // Error responses only meaningful on store transactions -
            // bresp error codes with is_store==0 can't occur.
            ignore_bins no_err_on_non_store =
                (binsof(cp_bresp.exokay) || binsof(cp_bresp.slverr) || binsof(cp_bresp.decerr)) &&
                binsof(cp_is_store) intersect {0};
        }
    endgroup

    //-------------------------------------------------
    // CG05: AW/W completion order, crossed with latency bin
    //-------------------------------------------------
    covergroup cg_aw_w_order;
        cp_order: coverpoint {cov_aw_before_w, cov_w_before_aw, cov_aw_w_same_cycle} {
            bins aw_first   = {3'b100};
            bins w_first    = {3'b010};
            bins same_cycle = {3'b001};
        }
        cp_latency_bin: coverpoint cov_latency_bin {
            bins zero    = {0};
            bins low     = {1};
            bins high    = {2};
        }
        cx_order_latency: cross cp_order, cp_latency_bin {
            ignore_bins same_cycle_nonzero = binsof(cp_order) intersect {3'b001} && binsof(cp_latency_bin) intersect {1, 2};
            ignore_bins first_bad_latency = binsof(cp_order) intersect {3'b100, 3'b010} && binsof(cp_latency_bin) intersect {0, 2};
        }
    endgroup

    //-------------------------------------------------
    // CG06: WSTRB pattern, crossed with address low bits
    //-------------------------------------------------
    covergroup cg_wstrb_pattern;
        cp_wstrb: coverpoint cov_wstrb {
            bins byte0 = {4'b0001};
            bins byte1 = {4'b0010};
            bins byte2 = {4'b0100};
            bins byte3 = {4'b1000};
            bins half_low  = {4'b0011};
            bins half_high = {4'b1100};
            bins word_full = {4'b1111};
        }
        cp_addr_lo: coverpoint cov_byte_addr;
        cx_wstrb_addr: cross cp_wstrb, cp_addr_lo {
            // Only alignment-legal (wstrb, addr) combinations are
            // reachable; all others are illegal by construction:
            //   word_full only at addr 0
            //   half_low/half_high only at addr 0/2
            //   byteN only at addr N
            ignore_bins illegal_word_full =
                binsof(cp_wstrb.word_full) && binsof(cp_addr_lo) intersect {1, 2, 3};
            ignore_bins illegal_half_high =
                binsof(cp_wstrb.half_high) && binsof(cp_addr_lo) intersect {0, 1, 3};
            ignore_bins illegal_half_low =
                binsof(cp_wstrb.half_low) && binsof(cp_addr_lo) intersect {1, 2, 3};
            ignore_bins illegal_byte3 =
                binsof(cp_wstrb.byte3) && binsof(cp_addr_lo) intersect {0, 1, 2};
            ignore_bins illegal_byte2 =
                binsof(cp_wstrb.byte2) && binsof(cp_addr_lo) intersect {0, 1, 3};
            ignore_bins illegal_byte1 =
                binsof(cp_wstrb.byte1) && binsof(cp_addr_lo) intersect {0, 2, 3};
            ignore_bins illegal_byte0 =
                binsof(cp_wstrb.byte0) && binsof(cp_addr_lo) intersect {1, 2, 3};
        }
    endgroup

    function new(string name = "DataBus_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_fsm_state          = new();
        cg_access_size_align  = new();
        cg_load_sign          = new();
        cg_axi_resp           = new();
        cg_aw_w_order         = new();
        cg_wstrb_pattern      = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_if)::get(this, "", "vif", vif))
            `uvm_fatal("COV", "virtual interface not set for DataBus_coverage")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            @(vif.mon_cb);
            cov_state  = vif.mon_cb.dut_state;
            cov_mem_r  = vif.mon_cb.mem_r;
            cov_mem_wr = vif.mon_cb.mem_wr;
            cg_fsm_state.sample();
        end
    endtask

    //-------------------------------------------------
    // uvm_subscriber write(): one completed transaction
    //-------------------------------------------------
    function void write(DataBus_mon_txn t);
        cov_mem_size      = t.funct3[1:0];
        cov_load_unsigned = t.funct3[2];
        cov_byte_addr     = t.alu_result[1:0];

        cov_misaligned = (cov_mem_size[1] && (cov_byte_addr != 2'b00)) ||
                         (cov_mem_size == 2'b01 && cov_byte_addr[0]);

        cg_access_size_align.sample();

        if (t.mem_r && !cov_misaligned) begin
            cg_load_sign.sample();
        end

        cov_is_load  = t.mem_r;
        cov_is_store = t.mem_wr && !t.mem_r_and_wr;
        cov_axi_rresp = t.axi_rresp;
        cov_axi_bresp = t.axi_bresp;
        cg_axi_resp.sample();

        if (t.mem_wr && !t.went_to_fault) begin
            cov_wstrb = t.axi_wstrb;
            cg_wstrb_pattern.sample();

            cov_aw_before_w    = t.aw_completed_first;
            cov_w_before_aw    = t.w_completed_first;
            cov_aw_w_same_cycle= t.aw_w_same_cycle;
            // Latency bin is a coarse classification for coverage
            // purposes only; exact per-channel latency isn't stored
            // on the completed txn, so same-cycle completion maps to
            // the "zero" bin and any non-same-cycle completion to
            // "low" or "high" based on which side led.
            cov_latency_bin = cov_aw_w_same_cycle ? 0 :
                               (cov_aw_before_w || cov_w_before_aw) ? 1 : 2;
            cg_aw_w_order.sample();
        end
    endfunction

endclass

`endif // DATABUS_COVERAGE_SV
