`ifndef DATABUS_AXI4LITE_COVERAGE_SV
`define DATABUS_AXI4LITE_COVERAGE_SV

//=================================================================
// databus_coverage : samples FSM state / access-size / alignment
// directly off the interface every clock (CG01, CG02, CG06), and
// subscribes to the monitor analysis ports for load-sign (CG03)
// and AXI response / handshake-order coverage (CG04, CG05).
//=================================================================
`uvm_analysis_imp_decl(_req_mon)
`uvm_analysis_imp_decl(_axi_mon)

class databus_coverage extends uvm_component;

    // Set by illegal_state_recovery_test around its deliberate
    // force/release of dut.state to an unused encoding, so that
    // intentional injection doesn't trip cg01_fsm_state's
    // illegal_bins (which correctly flags organic RTL bugs).
    static bit illegal_state_test_active = 0;

    `uvm_component_utils(databus_coverage)

    virtual DataBus_AXI4Lite_if.MON vif;

    uvm_analysis_imp_req_mon #(req_mon_item, databus_coverage) req_imp;
    uvm_analysis_imp_axi_mon #(axi_mon_item, databus_coverage) axi_imp;

    // sampled every clock for FSM / size / alignment / wstrb coverage
    bit [2:0] state_s;
    bit       mem_r_s, mem_wr_s;
    bit [1:0] size_s;
    bit       misaligned_s;
    bit       misaligned_s_d;
    bit [3:0] wstrb_s;

    // updated from req_mon_item for CG03
    bit       load_unsigned_s;
    bit [1:0] load_size_s;

    // updated from axi_mon_item for CG04/CG05
    bit [1:0]    rresp_s, bresp_s;
    bit          is_read_txn_s, is_write_txn_s;
    aw_w_order_e order_s;
    int unsigned order_latency_s;
    covergroup cg01_fsm_state;
        option.per_instance = 1;
        cp_state: coverpoint state_s {
            bins idle       = {3'd0};
            bins read_addr  = {3'd1};
            bins read_data  = {3'd2};
            bins write_req  = {3'd3};
            bins write_resp = {3'd4};
            bins fault      = {3'd5};
            illegal_bins illegal = {3'd6, 3'd7};  // unused 3-bit encodings; DUT's FSM never reaches these states
        }
        cp_req: coverpoint {mem_r_s, mem_wr_s} {
            bins none  = {2'b00};
            bins read  = {2'b10};
            bins write = {2'b01};
            bins both  = {2'b11};
        }
        cross cp_state, cp_req {
            // cp_req (mem_r/mem_wr) is only meaningfully sampled while the FSM
            // is idle deciding whether to accept a new request. Once state has
            // moved into read_addr/read_data/write_req/write_resp/fault, the
            // request lines no longer represent "requesting a new transaction"
            // in this pipeline architecture -- these combinations are
            // structurally unreachable, not a stimulus gap.
            ignore_bins non_idle_with_req =
                (binsof(cp_state.read_addr) || binsof(cp_state.read_data) ||
                 binsof(cp_state.write_req) || binsof(cp_state.write_resp) ||
                 binsof(cp_state.fault)) &&
                (binsof(cp_req.read) || binsof(cp_req.write) || binsof(cp_req.both));
        }
    endgroup

    covergroup cg02_access_size_align;
        option.per_instance = 1;
        cp_size: coverpoint size_s {
            bins byte_acc = {2'b00};
            bins half_acc = {2'b01};
            bins word_acc = {2'b10, 2'b11};
        }
      cp_align: coverpoint misaligned_s_d {
            bins aligned    = {1'b0};
            bins misaligned = {1'b1};
        }
        cp_state: coverpoint state_s {
            bins fault    = {3'd5};
            bins non_fault = default;
        }
        cross cp_size, cp_align {
            // A single-byte access has no alignment requirement -- any address
            // is valid for a byte read/write, so "misaligned byte access" is
            // not a meaningful/reachable condition in this DUT.
            ignore_bins byte_misaligned =
                binsof(cp_size.byte_acc) && binsof(cp_align.misaligned);
        }
        cross cp_align, cp_state {
            // An aligned access can never drive the FSM into FAULT (see
            // DataBus_AXI4Lite.v: state <= FAULT only under if(misaligned)).
            // aligned x fault is therefore structurally unreachable.
            ignore_bins aligned_never_faults = binsof(cp_align.aligned) && binsof(cp_state.fault);
        }

	endgroup

    covergroup cg03_load_sign;
        option.per_instance = 1;
        cp_unsigned: coverpoint load_unsigned_s {
            bins signed_load   = {1'b0};
            bins unsigned_load = {1'b1};
        }
        cp_size: coverpoint load_size_s {
            bins byte_sz = {2'b00};
            bins half_sz = {2'b01};
        }
        cross cp_unsigned, cp_size;
    endgroup

    covergroup cg04_axi_resp;
        option.per_instance = 1;
        cp_rresp: coverpoint rresp_s iff (is_read_txn_s) {
            bins okay   = {AXI_OKAY_C};
            bins slverr = {AXI_SLVERR_C};
            bins decerr = {AXI_DECERR_C};
            bins exokay = {AXI_EXOKAY_C};
        }
        cp_bresp: coverpoint bresp_s iff (is_write_txn_s) {
            bins okay   = {AXI_OKAY_C};
            bins slverr = {AXI_SLVERR_C};
            bins decerr = {AXI_DECERR_C};
            bins exokay = {AXI_EXOKAY_C};
        }
        cp_txn_kind: coverpoint {is_read_txn_s, is_write_txn_s} {
            bins read_txn  = {2'b10};
            bins write_txn = {2'b01};
        }
        cross cp_rresp, cp_txn_kind {
            ignore_bins rresp_on_write = binsof(cp_txn_kind.write_txn);
        }
        cross cp_bresp, cp_txn_kind {
            ignore_bins bresp_on_read = binsof(cp_txn_kind.read_txn);
        }
    endgroup

    covergroup cg05_aw_w_order;
        option.per_instance = 1;
        cp_order: coverpoint order_s iff (is_write_txn_s) {
            bins aw_first   = {AW_FIRST};
            bins w_first    = {W_FIRST};
            bins same_cycle = {SAME_CYCLE};
        }
        cp_latency: coverpoint order_latency_s iff (is_write_txn_s) {
            bins zero    = {0};
            bins short_l = {[1:3]};
            bins long_l  = {[4:$]};
        }
        cross cp_order, cp_latency {
            ignore_bins same_cycle_has_no_latency =
                binsof(cp_order.same_cycle) && (binsof(cp_latency.short_l) || binsof(cp_latency.long_l));
            ignore_bins nonzero_order_has_no_zero_latency =
                (binsof(cp_order.aw_first) || binsof(cp_order.w_first)) && binsof(cp_latency.zero);
        }
    endgroup

    covergroup cg06_wstrb_pattern;
        option.per_instance = 1;
        cp_wstrb: coverpoint wstrb_s {
            bins byte0 = {4'b0001};
            bins byte1 = {4'b0010};
            bins byte2 = {4'b0100};
            bins byte3 = {4'b1000};
            bins half_lo = {4'b0011};
            bins half_hi = {4'b1100};
            bins word    = {4'b1111};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        req_imp = new("req_imp", this);
        axi_imp = new("axi_imp", this);
        cg01_fsm_state         = new();
        cg02_access_size_align = new();
        cg03_load_sign         = new();
        cg04_axi_resp          = new();
        cg05_aw_w_order        = new();
        cg06_wstrb_pattern     = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_AXI4Lite_if.MON)::get(this, "", "vif", vif))
            `uvm_fatal("COV", "virtual interface not set for databus_coverage")
    endfunction

    // req_monitor callback : capture load size/sign at request time
    function void write_req_mon(req_mon_item t);
        load_unsigned_s = t.funct3[2];
        load_size_s     = t.funct3[1:0];
        if (t.mem_r) cg03_load_sign.sample();
    endfunction

    // axi_monitor callback
    function void write_axi_mon(axi_mon_item t);
        is_read_txn_s  = t.r_txn_valid;
        is_write_txn_s = t.w_txn_valid;
        rresp_s        = t.rresp;
        bresp_s        = t.bresp;
        order_s        = t.order;
        order_latency_s = t.order_latency;
        cg04_axi_resp.sample();
        if (t.w_txn_valid) cg05_aw_w_order.sample();
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            @(vif.mon_cb);
	    misaligned_s_d = misaligned_s;
            state_s      = vif.mon_cb.fsm_state;
            mem_r_s      = vif.mon_cb.mem_r;
            mem_wr_s     = vif.mon_cb.mem_wr;
            size_s       = vif.mon_cb.funct3[1:0];
            misaligned_s = vif.mon_cb.misalign_load || vif.mon_cb.misalign_store;
            wstrb_s      = vif.mon_cb.axi_wstrb;

            if (!databus_coverage::illegal_state_test_active) cg01_fsm_state.sample();
            cg02_access_size_align.sample();
            if (vif.mon_cb.axi_wvalid) cg06_wstrb_pattern.sample();
        end
    endtask

endclass

`endif
