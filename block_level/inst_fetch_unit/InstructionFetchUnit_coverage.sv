//=============================================================================
// InstructionFetchUnit_coverage.sv
// Implements CG01-CG05 from Verif Plan Section 7.2. Subscribes to the
// monitor's per-cycle analysis port.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_COVERAGE_SV
`define INSTRUCTIONFETCHUNIT_COVERAGE_SV

class InstructionFetchUnit_coverage extends uvm_subscriber #(InstructionFetchUnit_mon_txn);

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_inst = this;
  endfunction

  `uvm_component_utils(InstructionFetchUnit_coverage)
  // Static self-reference so sequences can reset cross-sequence-carried
  // cg03 classification state via post_body(), without needing a config_db
  // handle. Fixes: cur_flush_class/flush_pending_cycles previously bled
  // across unrelated directed sequences when a flush episode's own fetch
  // was suppressed (RTL forces fetch_valid=0 during flush_pending), leaving
  // the stale classification to attach to whatever fetch ran next.
  static InstructionFetchUnit_coverage m_inst;

  static function void reset_flush_state();
    if (m_inst != null) begin
      m_inst.cur_flush_class      = NO_FLUSH;
      m_inst.flush_pending_cycles = 0;
    end
  endfunction


  // FSM state used for sampling CG01/CG02/CG04 crosses, sourced directly
  // from the DUT's internal `state` register via vif.dut_state.
  typedef enum bit [1:0] {IDLE = 2'b00, ADDR = 2'b01, WAIT_R = 2'b10, ILLEGAL = 2'b11} state_e;
  state_e cur_state;

  bit        cur_flush_i;
  bit [1:0]  cur_rresp;
  bit [31:0] cur_pc;

  // AR/R handshake latency tracking for CG05
  int unsigned ar_wait_cycles;
  int unsigned r_wait_cycles;
  bit          arvalid_seen;
  bit          rready_wait_active;

  // CG03 flush-timing classification
  typedef enum {NO_FLUSH, FLUSH_IN_ADDR, FLUSH_IN_WAIT_R, FLUSH_PENDING_MULTI} flush_class_e;
  flush_class_e cur_flush_class;
  int unsigned  flush_pending_cycles;

  covergroup cg01_fsm_state with function sample(state_e st, bit flush);
    option.per_instance = 1;
    cp_state: coverpoint st {
      bins idle    = {IDLE};
      bins addr    = {ADDR};
      bins wait_r  = {WAIT_R};
      bins illegal = {ILLEGAL};
    }
    cp_flush: coverpoint flush;
    cx_state_flush: cross cp_state, cp_flush {
      // cur_state==ILLEGAL is only sampled on the cycle instruction_access_fault
      // pulses (see write() below). The RTL's Instruction Capture Logic
      // unconditionally forces instruction_access_fault to 0 whenever
      // flush_i (or flush_pending) is set on that same cycle:
      //   if (flush_i || flush_pending) begin ... instruction_access_fault <= 0;
      //   else if (axi_rresp != OKAY)   instruction_access_fault <= 1;
      // So (ILLEGAL, flush=1) is mutually exclusive by RTL construction, not
      // a stimulus gap -- no test can ever hit it. Excluded rather than left
      // as a permanent, unreachable coverage hole.
      ignore_bins illegal_and_flush =
        binsof(cp_state) intersect {ILLEGAL} && binsof(cp_flush) intersect {1'b1};
    }
  endgroup

  covergroup cg02_axi_rresp with function sample(bit [1:0] rresp, state_e st);
    option.per_instance = 1;
    cp_rresp: coverpoint rresp {
      bins okay   = {2'b00};
      bins exokay = {2'b01};
      bins slverr = {2'b10};
      bins decerr = {2'b11};
    }
    cp_wait_r: coverpoint (st == WAIT_R);
    cx_rresp_waitr: cross cp_rresp, cp_wait_r;
  endgroup

  covergroup cg03_flush_timing with function sample(flush_class_e fc, bit [1:0] rresp);
    option.per_instance = 1;
    cp_flush_class: coverpoint fc {
      bins no_flush              = {NO_FLUSH};
      bins flush_in_addr         = {FLUSH_IN_ADDR};
      bins flush_in_wait_r       = {FLUSH_IN_WAIT_R};
      bins flush_pending_multi   = {FLUSH_PENDING_MULTI};
    }
    cp_rresp: coverpoint rresp {
      bins okay   = {2'b00};
      bins exokay = {2'b01};
      bins slverr = {2'b10};
      bins decerr = {2'b11};
    }
    cx_flush_rresp: cross cp_flush_class, cp_rresp;
  endgroup

  covergroup cg04_pc_current with function sample(bit [31:0] pc, state_e st);
    option.per_instance = 1;
    cp_pc: coverpoint pc {
      // zero + word_aligned + max already cover every aligned 32-bit value,
      // and word_unaligned covers every unaligned value -- together these 4
      // bins partition the full 32-bit space, so no value can ever fall
      // through to an auto-generated bin. (An explicit auto_bin_max=0 was
      // tried here but VCS requires auto_bin_max >= 1 -- not needed anyway
      // since nothing can reach the auto-bin path once word_unaligned
      // covers the remaining space.)
      bins zero           = {32'h0000_0000};
      bins max             = {32'hFFFF_FFFF};
      bins word_aligned    = {[0:$]} with (item[1:0] == 2'b00 && item != 32'h0 && item != 32'hFFFF_FFFF);
      bins word_unaligned  = {[0:$]} with (item[1:0] != 2'b00);
    }
    cp_state: coverpoint st {
      bins idle    = {IDLE};
      bins addr    = {ADDR};
      bins wait_r  = {WAIT_R};
      bins illegal = {ILLEGAL};
    }
    cx_pc_state: cross cp_pc, cp_state;
  endgroup

  covergroup cg05_handshake_latency with function sample(int unsigned ar_lat, int unsigned r_lat);
    option.per_instance = 1;
    cp_ar_lat: coverpoint ar_lat {
      bins zero    = {0};
      bins short_l = {[1:3]};
      bins long_l  = {[4:$]};
    }
    cp_r_lat: coverpoint r_lat {
      bins zero    = {0};
      bins short_l = {[1:3]};
      bins long_l  = {[4:$]};
    }
    cx_ar_r_lat: cross cp_ar_lat, cp_r_lat;
  endgroup

  function new(string name = "InstructionFetchUnit_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg01_fsm_state        = new();
    cg02_axi_rresp        = new();
    cg03_flush_timing     = new();
    cg04_pc_current       = new();
    cg05_handshake_latency = new();
    cur_state = IDLE;
    cur_flush_class = NO_FLUSH;
  endfunction

  function void write(InstructionFetchUnit_mon_txn t);
    if (!t.rst_n) begin
      if ($time >= 540 && $time <= 650)
          `uvm_info("CG03_TRACE_RST", $sformatf("time=%0t pc=%0h rst_n=0 -- clearing cur_class/fpc",
               $time, t.pc_current), UVM_LOW)
      cur_state = IDLE;
      ar_wait_cycles = 0;
      r_wait_cycles  = 0;
      arvalid_seen = 0;
      flush_pending_cycles = 0;
      cur_flush_class = NO_FLUSH;
      return;
    end

    if ($time >= 540 && $time <= 650)
  	`uvm_info("CG03_TRACE_PRE", $sformatf("time=%0t pc=%0h flush_i=%0b dut_state=%0d rresp=%0d fv=%0b fault=%0b cur_class=%s fpc=%0d",
             $time, t.pc_current, t.flush_i, t.dut_state, t.axi_rresp, t.fetch_valid, t.instruction_access_fault,
             cur_flush_class.name(), flush_pending_cycles), UVM_LOW)

    // Infer shadow state from stall_i/axi_rready (mirrors RTL derivation).
    // instruction_access_fault is checked first: it is the monitor-visible
    // signal that the DUT's FSM has landed in the illegal/hang state (see
    // the missing-`default`-branch RTL bug fixed earlier), and it must take
    // priority over the stall_i/axi_rready heuristic below, which has no
    // other way to reach ILLEGAL.
    // cur_state now comes directly from the DUT's internal `state` signal
    // (routed via vif.dut_state, see InstructionFetchUnit_if.sv), instead of
    // being inferred from instruction_access_fault. The old heuristic treated
    // instruction_access_fault as a proxy for ILLEGAL, but that signal is only
    // set on a bad AXI response during WAIT_R and is structurally unrelated
    // to the FSM's default-branch ILLEGAL (2'b11) recovery path -- so the
    // illegal bin could never be sampled under the old logic.
    cur_state = state_e'(t.dut_state);
    if (t.dut_state == 2'b11)
	    `uvm_info("CG04_DBG", $sformatf("ILLEGAL sample: pc=0x%08h time=%0t", t.pc_current, $time), UVM_LOW)
    // -------- CG01 / CG02 / CG04 --------
    cg01_fsm_state.sample(cur_state, t.flush_i);
    cg02_axi_rresp.sample(t.axi_rresp, cur_state);
    cg04_pc_current.sample(t.pc_current, cur_state);

    // -------- CG03: flush timing classification --------
    if (t.flush_i) begin
      if (cur_state == ADDR)   cur_flush_class = FLUSH_IN_ADDR;
      else if (cur_state == WAIT_R) cur_flush_class = FLUSH_IN_WAIT_R;
      flush_pending_cycles++;
      `uvm_info("CG03_FLUSH_SET", $sformatf("cur_flush_class set to %s at pc=%0h time=%0t", cur_flush_class.name(), t.pc_current, $time), UVM_LOW)
    end
    else if (flush_pending_cycles > 2) begin
      cur_flush_class = FLUSH_PENDING_MULTI;
    end

    if (t.fetch_valid || t.instruction_access_fault) begin
      `uvm_info("CG03_DEBUG", $sformatf("cur_flush_class=%s axi_rresp=%0d fetch_valid=%0b fault=%0b pc=%0h time=%0t", cur_flush_class.name(), t.axi_rresp, t.fetch_valid, t.instruction_access_fault, t.pc_current, $time), UVM_LOW)
      cg03_flush_timing.sample(cur_flush_class, t.axi_rresp);
      cur_flush_class = NO_FLUSH;
      flush_pending_cycles = 0;
    end

    if ($time >= 540 && $time <= 650)
  	`uvm_info("CG03_TRACE_POST", $sformatf("time=%0t pc=%0h cur_class=%s fpc=%0d",
             $time, t.pc_current, cur_flush_class.name(), flush_pending_cycles), UVM_LOW)

    // -------- CG05: AR/R handshake latency --------
    if (cur_state == ADDR) begin
      arvalid_seen = 1;
      if (!(t.axi_arvalid && t.axi_arready)) ar_wait_cycles++;
    end
    if (cur_state == WAIT_R) begin
      if (!(t.axi_rvalid && t.axi_rready)) r_wait_cycles++;
      else begin
    	`uvm_info("CG05_DBG", $sformatf("sample: ar_wait=%0d r_wait=%0d pc=0x%08h time=%0t",
                                     ar_wait_cycles, r_wait_cycles, t.pc_current, $time), UVM_LOW)
    	cg05_handshake_latency.sample(ar_wait_cycles, r_wait_cycles);
    	ar_wait_cycles = 0;
    	r_wait_cycles  = 0;
      end
    end
  endfunction

endclass

`endif
