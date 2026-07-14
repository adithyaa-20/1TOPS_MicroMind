//=============================================================================
// InstructionFetchUnit_coverage.sv
// Implements CG01-CG05 from Verif Plan Section 7.2. Subscribes to the
// monitor's per-cycle analysis port.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_COVERAGE_SV
`define INSTRUCTIONFETCHUNIT_COVERAGE_SV

class InstructionFetchUnit_coverage extends uvm_subscriber #(InstructionFetchUnit_mon_txn);

  `uvm_component_utils(InstructionFetchUnit_coverage)

  // Shadow FSM state, tracked the same way the scoreboard tracks it, purely
  // for sampling CG01/CG02/CG04 crosses (state is not a DUT output, so it is
  // inferred from stall_i/axi_rready exactly as the RTL derives them).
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
    cx_state_flush: cross cp_state, cp_flush;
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
      bins zero           = {32'h0000_0000};
      bins max             = {32'hFFFF_FFFF};
      bins word_aligned    = {[0:$]} with (item[1:0] == 2'b00 && item != 32'h0 && item != 32'hFFFF_FFFF);
      bins word_unaligned  = {[0:$]} with (item[1:0] != 2'b00);
      bins mid_range       = default;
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
      cur_state = IDLE;
      ar_wait_cycles = 0;
      r_wait_cycles  = 0;
      arvalid_seen = 0;
      flush_pending_cycles = 0;
      cur_flush_class = NO_FLUSH;
      return;
    end

    // Infer shadow state from stall_i/axi_rready (mirrors RTL derivation).
    // instruction_access_fault is checked first: it is the monitor-visible
    // signal that the DUT's FSM has landed in the illegal/hang state (see
    // the missing-`default`-branch RTL bug fixed earlier), and it must take
    // priority over the stall_i/axi_rready heuristic below, which has no
    // other way to reach ILLEGAL.
    if (t.instruction_access_fault)
      cur_state = ILLEGAL;
    else if (!t.stall_i)
      cur_state = IDLE;
    else if (t.axi_rready)
      cur_state = WAIT_R;
    else
      cur_state = ADDR;

    // -------- CG01 / CG02 / CG04 --------
    cg01_fsm_state.sample(cur_state, t.flush_i);
    cg02_axi_rresp.sample(t.axi_rresp, cur_state);
    cg04_pc_current.sample(t.pc_current, cur_state);

    // -------- CG03: flush timing classification --------
    if (t.flush_i) begin
      if (cur_state == ADDR)   cur_flush_class = FLUSH_IN_ADDR;
      else if (cur_state == WAIT_R) cur_flush_class = FLUSH_IN_WAIT_R;
      flush_pending_cycles++;
    end
    else if (flush_pending_cycles > 2) begin
      cur_flush_class = FLUSH_PENDING_MULTI;
    end

    if (t.fetch_valid || t.instruction_access_fault) begin
      cg03_flush_timing.sample(cur_flush_class, t.axi_rresp);
      cur_flush_class = NO_FLUSH;
      flush_pending_cycles = 0;
    end

    // -------- CG05: AR/R handshake latency --------
    if (cur_state == ADDR) begin
      arvalid_seen = 1;
      if (!(t.axi_arvalid && t.axi_arready)) ar_wait_cycles++;
    end
    if (cur_state == WAIT_R) begin
      if (!(t.axi_rvalid && t.axi_rready)) r_wait_cycles++;
      else begin
        cg05_handshake_latency.sample(ar_wait_cycles, r_wait_cycles);
        ar_wait_cycles = 0;
        r_wait_cycles  = 0;
      end
    end
  endfunction

endclass

`endif
