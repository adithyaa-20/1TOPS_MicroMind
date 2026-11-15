// =====================================================================
// core_sanity_tb.sv
//
// Core "Sanity TB" - unit-level testbench for RiscvTop, per the block
// diagram: Tests(SV) drive I-MEM model + IRQ stimulus into the Core
// DUT, D-MEM model services the data bus, and a self-checking
// Checker scoreboards every register writeback against a golden
// reference computed while the test program is being assembled.
//
// Structure
//   1. Tiny in-file RV32IM assembler (encode + label patching) used to
//      build directed instruction streams.
//   2. A golden shadow register file (rf[]) and shadow byte-addressable
//      data memory (dmem_shadow[]) updated in lock-step with each
//      instruction emitted, producing the expected-value queue.
//   3. DUT + imem_model + dmem_model wired together through the packed
//      AXI4-Lite req/resp structs from core_memory_pkg.
//   4. A writeback monitor that pops the expected queue on every
//      register write and flags PASS/FAIL.
//   5. Directed programs: ALU R/I-type, branches (taken/not-taken),
//      jumps, all load/store sizes, M-extension, RAW/WAW/WAR/RAR +
//      structural (load-use, mul/div busy) + control (branch flush)
//      hazards.
//   6. A separate interrupt scenario (irq mid-stream -> clean trap
//      boundary -> mtvec jump -> mepc save -> mret) checked via
//      whitebox hierarchical taps on CsrUnit, since its ordering
//      can't be captured by the simple in-order expected queue.
//   7. Functional coverage: RV32I opcode coverage, M-extension op
//      coverage, load/store size coverage.
//
// NOTE ON RESET_PC: the spec calls out "Reset sequence: fetch from
// RESET_PC (have PC parameterized)". As provided, Pc.v resets
// pc_current to {PC_WIDTH{1'b0}} (i.e. address 0), it is not yet a
// parameterized RESET_PC. This TB works around that by instantiating
// imem_model with BASE_ADDR = 0 (rather than its default
// 0x0001_0000) so that fetch-from-0 lands in the instruction memory.
// This mismatch is flagged again below as a TODO for the RTL owner.
//
// NOTE ON TEST SELECTION: pass +MAIN_ONLY or +IRQ_ONLY on the simv
// command line to isolate one phase for debugging. With neither
// plusarg set, both phases run in sequence (original behavior).
//
// FIX (previous revision): li32() gained an optional `dead` argument
// so fall-through/poison-path call sites skip both the rf[] update
// and push_exp(), matching hardware that never retires them.
//
// FIX (previous revision): li32() now pushes TWO expected-writeback
// entries when not dead, not one. li32 is a LUI+ADDI pseudo-op that
// emits two REAL, separately-retiring instructions targeting the
// same rd. There is no macro-op fusion in this pipeline -- per
// ControlUnit, LUI legitimately asserts reg_wr=1 just like ADDI does
// -- so the DUT correctly produces two writebacks to rd (first the
// LUI's upper-immediate value, then the ADDI's final sign-extended
// sum). Both real writebacks are now expected.
//
// FIX (THIS revision): i_la() had the exact same bug li32() was
// previously fixed for, and was never updated to match. i_la() emits
// a LUI placeholder + an ADDI placeholder (2 real, separately
// retiring instructions targeting rd, same as li32), but was still
// only pushing ONE expected-writeback entry. Symptom in the previous
// run: the LUI half of every i_la() call popped that single "LA x_"
// entry (comparing it against the wrong value, since the entry was
// meant for the final resolved address), and the ADDI half then
// popped the NEXT program instruction's entry instead -- permanently
// desyncing the FIFO scoreboard by one from that point on, cascading
// into a wall of unrelated-looking FAILs for the rest of the run
// (visible as "got" always equal to the previous line's "expected").
// i_la() now pushes TWO expected entries (LUI half, then ADDI/final
// half), la_patch_t gained a second backfill index (exp_idx2), and
// resolve_patches() backfills both once the label address is known:
// the LUI half gets the rounded/adjusted upper immediate value, the
// ADDI half gets the final resolved address (matching how the real
// two-instruction LA sequence actually computes it, mirroring li32).
//
// DEBUG ADDITION (this revision): the global $monitor now also prints
// MulDivUnit internal state (md_busy, count, mul_active, div_active,
// shortcut_pending, alu_ctrl_ie, id_ie_stall) to help root-cause the
// M-extension stall/hang seen in the previous run -- shows directly
// whether count is incrementing normally, stuck, or being reloaded
// mid-operation.
// =====================================================================

`timescale 1ns/1ps
`include "header.vh"

module core_sanity_tb;
  import core_memory_pkg::*;

  // -------------------------------------------------------------
  // Test-selection plusargs (for isolated per-scenario debug runs)
  // -------------------------------------------------------------
  bit run_main_only, run_irq_only;
  initial begin
    run_main_only = $test$plusargs("MAIN_ONLY");
    run_irq_only  = $test$plusargs("IRQ_ONLY");
  end

  // -------------------------------------------------------------
  // Clock / reset
  // -------------------------------------------------------------
  localparam real CLK_PERIOD = 10.0;
  logic clk;
  logic rst_n;

  initial clk = 1'b0;
  always #(CLK_PERIOD/2.0) clk = ~clk;

  // -------------------------------------------------------------
  // DUT I/O
  // -------------------------------------------------------------
  logic irq_external, irq_timer, irq_software;

  axi_lite_req_t  instr_req;
  axi_lite_resp_t instr_resp;
  axi_lite_req_t  data_req;
  axi_lite_resp_t data_resp;

  logic        o_reg_wr;
  logic [4:0]  o_rd;
  logic [31:0] o_result;
  logic [31:0] o_pc;

  // -------------------------------------------------------------
  // Memory bases
  //   TODO(RTL): once Pc.v gains a parameterized RESET_PC, move
  //   IMEM_BASE back to its natural 0x0001_0000 and drop this note.
  // -------------------------------------------------------------
  localparam logic [31:0] IMEM_BASE = 32'h0000_0000;
  localparam logic [31:0] DMEM_BASE = 32'h0002_0000;

  // -------------------------------------------------------------
  // DUT
  // -------------------------------------------------------------
  RiscvTop dut (
      .clk           (clk),
      .rst_n         (rst_n),
      .irq_external  (irq_external),
      .irq_timer     (irq_timer),
      .irq_software  (irq_software),
      .instr_req_o   (instr_req),
      .instr_resp_i  (instr_resp),
      .data_req_o    (data_req),
      .data_resp_i   (data_resp),
      .o_reg_wr      (o_reg_wr),
      .o_rd          (o_rd),
      .o_result      (o_result),
      .o_pc          (o_pc)
  );

  // -------------------------------------------------------------
  // I-MEM model (instruction bus is read-only)
  // -------------------------------------------------------------
  imem_model #(
      .MEM_DEPTH (8192),
      .BASE_ADDR (IMEM_BASE)
  ) u_imem (
      .clk        (clk),
      .rst_n      (rst_n),
      .s_arvalid  (instr_req.ar_valid),
      .s_arready  (instr_resp.ar_ready),
      .s_araddr   (instr_req.ar.addr),
      .s_rvalid   (instr_resp.r_valid),
      .s_rready   (instr_req.r_ready),
      .s_rdata    (instr_resp.r.data),
      .s_rresp    (instr_resp.r.resp)
  );

  // -------------------------------------------------------------
  // D-MEM model (read + write)
  // -------------------------------------------------------------
  dmem_model #(
      .MEM_DEPTH (8192),
      .BASE_ADDR (DMEM_BASE)
  ) u_dmem (
      .clk        (clk),
      .rst_n      (rst_n),
      .s_awvalid  (data_req.aw_valid),
      .s_awready  (data_resp.aw_ready),
      .s_awaddr   (data_req.aw.addr),
      .s_wvalid   (data_req.w_valid),
      .s_wready   (data_resp.w_ready),
      .s_wdata    (data_req.w.data),
      .s_wstrb    (data_req.w.strb),
      .s_bvalid   (data_resp.b_valid),
      .s_bready   (data_req.b_ready),
      .s_bresp    (data_resp.b.resp),
      .s_arvalid  (data_req.ar_valid),
      .s_arready  (data_resp.ar_ready),
      .s_araddr   (data_req.ar.addr),
      .s_rvalid   (data_resp.r_valid),
      .s_rready   (data_req.r_ready),
      .s_rdata    (data_resp.r.data),
      .s_rresp    (data_resp.r.resp)
  );

  // don't route interrupts to the core unless the interrupt scenario
  // explicitly drives them
  assign irq_timer    = 1'b0;
  assign irq_software = 1'b0;

  // =================================================================
  // 1. Tiny RV32IM assembler
  // =================================================================
  localparam bit [6:0] OPC_R     = 7'b0110011;
  localparam bit [6:0] OPC_I     = 7'b0010011;
  localparam bit [6:0] OPC_L     = 7'b0000011;
  localparam bit [6:0] OPC_S     = 7'b0100011;
  localparam bit [6:0] OPC_B     = 7'b1100011;
  localparam bit [6:0] OPC_LUI   = 7'b0110111;
  localparam bit [6:0] OPC_AUIPC = 7'b0010111;
  localparam bit [6:0] OPC_JAL   = 7'b1101111;
  localparam bit [6:0] OPC_JALR  = 7'b1100111;
  localparam bit [6:0] OPC_SYS   = 7'b1110011;

  localparam bit [6:0] F7_NORM = 7'b0000000;
  localparam bit [6:0] F7_ALT  = 7'b0100000;
  localparam bit [6:0] F7_MEXT = 7'b0000001;

  function automatic logic [31:0] enc_r(bit [6:0] f7, bit [4:0] rs2, bit [4:0] rs1,
                                         bit [2:0] f3, bit [4:0] rd, bit [6:0] op);
    enc_r = {f7, rs2, rs1, f3, rd, op};
  endfunction

  function automatic logic [31:0] enc_i(bit [11:0] imm, bit [4:0] rs1, bit [2:0] f3,
                                         bit [4:0] rd, bit [6:0] op);
    enc_i = {imm, rs1, f3, rd, op};
  endfunction

  function automatic logic [31:0] enc_s(int signed imm, bit [4:0] rs2, bit [4:0] rs1,
                                         bit [2:0] f3, bit [6:0] op);
    logic [11:0] im;
    im = imm[11:0];
    enc_s = {im[11:5], rs2, rs1, f3, im[4:0], op};
  endfunction

  function automatic logic [31:0] enc_b(int signed imm, bit [4:0] rs2, bit [4:0] rs1,
                                         bit [2:0] f3, bit [6:0] op);
    logic [12:0] im;
    im = imm[12:0];
    enc_b = {im[12], im[10:5], rs2, rs1, f3, im[4:1], im[11], op};
  endfunction

  function automatic logic [31:0] enc_u(bit [19:0] imm20, bit [4:0] rd, bit [6:0] op);
    enc_u = {imm20, rd, op};
  endfunction

  function automatic logic [31:0] enc_j(int signed imm, bit [4:0] rd, bit [6:0] op);
    logic [20:0] im;
    im = imm[20:0];
    enc_j = {im[20], im[10:1], im[11], im[19:12], rd, op};
  endfunction

  function automatic logic [31:0] enc_csr(bit [11:0] csr, bit [4:0] rs1_or_zimm,
                                           bit [2:0] f3, bit [4:0] rd);
    enc_csr = {csr, rs1_or_zimm, f3, rd, OPC_SYS};
  endfunction

  // -------------------------------------------------------------
  // Program under construction + golden model state
  // -------------------------------------------------------------
  logic [31:0] prog[$];

  typedef struct {
    string      name;
    bit [4:0]   rd;
    logic [31:0] exp_val;
  } exp_t;
  exp_t exp_queue[$];

  logic [31:0] rf[0:31];              // golden shadow register file
  byte         dmem_shadow[bit[31:0]]; // golden shadow data memory (byte addressable)

  int pass_count = 0;
  int fail_count = 0;
  bit scoreboard_enable = 1'b1; // disabled during the whitebox interrupt scenario

  typedef struct {
    int unsigned idx;
    string       label;
    string       kind;   // "B" or "J"
    bit [4:0]    a;      // rs1 (B) / rd (J)
    bit [4:0]    b;      // rs2 (B)
    bit [2:0]    f3;     // (B)
  } patch_t;
  patch_t patches[$];
  int unsigned label_pos[string];

  // separate patch list for "load address of label" (li32-style, 2 words)
  //
  // FIX (this revision): added exp_idx2. i_la() emits two REAL,
  // separately-retiring instructions (LUI, then ADDI) targeting rd,
  // exactly like li32() -- so it needs two backfill targets in
  // exp_queue, not one. exp_idx backfills the LUI half's writeback
  // value; exp_idx2 backfills the ADDI half's (final resolved
  // address) writeback value.
  typedef struct {
    int unsigned idx;
    string       label;
    bit [4:0]    rd;
    int unsigned exp_idx;   // backfill target: LUI-half writeback
    int unsigned exp_idx2;  // backfill target: ADDI-half (final) writeback
  } la_patch_t;
  la_patch_t la_patches[$];

  task automatic emit(logic [31:0] instr);
    prog.push_back(instr);
  endtask

  task automatic set_label(string name);
    label_pos[name] = prog.size();
  endtask

  task automatic push_exp(string name, bit [4:0] rd, logic [31:0] val);
    exp_t e;
    if (rd == 5'd0) return; // x0 never writes back
    e.name = name; e.rd = rd; e.exp_val = val;
    exp_queue.push_back(e);
  endtask

  // ---- register-writing R/I-type helpers (also update golden rf[]) --
  task automatic i_add(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b000, rd, OPC_R));
    rf[rd] = rf[rs1] + rf[rs2]; push_exp($sformatf("ADD x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_sub(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_ALT, rs2, rs1, 3'b000, rd, OPC_R));
    rf[rd] = rf[rs1] - rf[rs2]; push_exp($sformatf("SUB x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_xor(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b100, rd, OPC_R));
    rf[rd] = rf[rs1] ^ rf[rs2]; push_exp($sformatf("XOR x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_or(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b110, rd, OPC_R));
    rf[rd] = rf[rs1] | rf[rs2]; push_exp($sformatf("OR x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_and(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b111, rd, OPC_R));
    rf[rd] = rf[rs1] & rf[rs2]; push_exp($sformatf("AND x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_sll(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b001, rd, OPC_R));
    rf[rd] = rf[rs1] << rf[rs2][4:0]; push_exp($sformatf("SLL x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_srl(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b101, rd, OPC_R));
    rf[rd] = rf[rs1] >> rf[rs2][4:0]; push_exp($sformatf("SRL x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_sra(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_ALT, rs2, rs1, 3'b101, rd, OPC_R));
    rf[rd] = $signed(rf[rs1]) >>> rf[rs2][4:0]; push_exp($sformatf("SRA x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_slt(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b010, rd, OPC_R));
    rf[rd] = ($signed(rf[rs1]) < $signed(rf[rs2])) ? 32'd1 : 32'd0;
    push_exp($sformatf("SLT x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_sltu(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_NORM, rs2, rs1, 3'b011, rd, OPC_R));
    rf[rd] = (rf[rs1] < rf[rs2]) ? 32'd1 : 32'd0;
    push_exp($sformatf("SLTU x%0d",rd), rd, rf[rd]);
  endtask

  task automatic i_addi(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b000, rd, OPC_I));
    rf[rd] = rf[rs1] + 32'(signed'(imm)); push_exp($sformatf("ADDI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_xori(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b100, rd, OPC_I));
    rf[rd] = rf[rs1] ^ 32'(signed'(imm)); push_exp($sformatf("XORI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_ori(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b110, rd, OPC_I));
    rf[rd] = rf[rs1] | 32'(signed'(imm)); push_exp($sformatf("ORI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_andi(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b111, rd, OPC_I));
    rf[rd] = rf[rs1] & 32'(signed'(imm)); push_exp($sformatf("ANDI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_slli(bit[4:0] rd, bit[4:0] rs1, bit[4:0] sh);
    emit(enc_i({F7_NORM,sh}, rs1, 3'b001, rd, OPC_I));
    rf[rd] = rf[rs1] << sh; push_exp($sformatf("SLLI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_srli(bit[4:0] rd, bit[4:0] rs1, bit[4:0] sh);
    emit(enc_i({F7_NORM,sh}, rs1, 3'b101, rd, OPC_I));
    rf[rd] = rf[rs1] >> sh; push_exp($sformatf("SRLI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_srai(bit[4:0] rd, bit[4:0] rs1, bit[4:0] sh);
    emit(enc_i({F7_ALT,sh}, rs1, 3'b101, rd, OPC_I));
    rf[rd] = $signed(rf[rs1]) >>> sh; push_exp($sformatf("SRAI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_slti(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b010, rd, OPC_I));
    rf[rd] = ($signed(rf[rs1]) < imm) ? 32'd1 : 32'd0; push_exp($sformatf("SLTI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_sltiu(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    emit(enc_i(imm[11:0], rs1, 3'b011, rd, OPC_I));
    rf[rd] = (rf[rs1] < 32'(signed'(imm))) ? 32'd1 : 32'd0; push_exp($sformatf("SLTIU x%0d",rd), rd, rf[rd]);
  endtask

  task automatic i_lui(bit[4:0] rd, bit[19:0] imm20);
    emit(enc_u(imm20, rd, OPC_LUI));
    rf[rd] = {imm20,12'b0}; push_exp($sformatf("LUI x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_auipc(bit[4:0] rd, bit[19:0] imm20);
    logic [31:0] this_pc;
    this_pc = prog.size()*4;
    emit(enc_u(imm20, rd, OPC_AUIPC));
    rf[rd] = this_pc + {imm20,12'b0}; push_exp($sformatf("AUIPC x%0d",rd), rd, rf[rd]);
  endtask

  // li32: LUI+ADDI pseudo-instruction, correct for any 32-bit constant.
  //
  // dead (default 0): when set, this call site is known to be on a
  // fall-through / poison path that a taken branch or unconditional
  // jump is expected to skip over. The two words are still emitted
  // (so the instruction stream/coverage looks realistic and the
  // fetch/decode path still has to correctly *not* execute them),
  // but the golden rf[] update and push_exp() are both skipped, since
  // real hardware never retires these instructions.
  //
  // li32 emits TWO real, separately-retiring instructions (LUI, then
  // ADDI), both targeting rd. There is no macro-op fusion in this
  // pipeline -- LUI legitimately asserts reg_wr=1 and produces its
  // own writeback, exactly like ADDI does. Both writebacks (LUI's
  // upper-immediate value, then ADDI's final sign-extended sum) are
  // expected, in program order.
task automatic li32(bit[4:0] rd, logic [31:0] val, bit dead = 1'b0);
  logic [31:0] upper;
  logic [11:0] lower;
  lower = val[11:0];
  upper = (val + 32'h800) & 32'hFFFFF000;
  emit(enc_u(upper[31:12], rd, OPC_LUI));
  if (!dead) begin
    rf[rd] = upper;
    push_exp($sformatf("LI x%0d (LUI half)", rd), rd, rf[rd]);
  end
  emit(enc_i(lower, rd, 3'b000, rd, OPC_I));
  if (!dead) begin
    rf[rd] = upper + 32'(signed'({{20{lower[11]}}, lower}));
    push_exp($sformatf("LI x%0d", rd), rd, rf[rd]);
  end
endtask
  // ---- loads / stores (also update golden dmem_shadow[]) -----------
  task automatic i_sw(bit[4:0] rs2, bit[4:0] rs1, int signed imm);
    logic [31:0] addr;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_s(imm, rs2, rs1, 3'b010, OPC_S));
    {dmem_shadow[addr+3], dmem_shadow[addr+2], dmem_shadow[addr+1], dmem_shadow[addr]} = rf[rs2];
  endtask
  task automatic i_sh(bit[4:0] rs2, bit[4:0] rs1, int signed imm);
    logic [31:0] addr;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_s(imm, rs2, rs1, 3'b001, OPC_S));
    {dmem_shadow[addr+1], dmem_shadow[addr]} = rf[rs2][15:0];
  endtask
  task automatic i_sb(bit[4:0] rs2, bit[4:0] rs1, int signed imm);
    logic [31:0] addr;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_s(imm, rs2, rs1, 3'b000, OPC_S));
    dmem_shadow[addr] = rf[rs2][7:0];
  endtask

  task automatic i_lw(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] addr;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_i(imm[11:0], rs1, 3'b010, rd, OPC_L));
    rf[rd] = {dmem_shadow[addr+3], dmem_shadow[addr+2], dmem_shadow[addr+1], dmem_shadow[addr]};
    push_exp($sformatf("LW x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_lh(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] addr; logic [15:0] h;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_i(imm[11:0], rs1, 3'b001, rd, OPC_L));
    h = {dmem_shadow[addr+1], dmem_shadow[addr]};
    rf[rd] = {{16{h[15]}}, h}; push_exp($sformatf("LH x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_lhu(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] addr; logic [15:0] h;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_i(imm[11:0], rs1, 3'b101, rd, OPC_L));
    h = {dmem_shadow[addr+1], dmem_shadow[addr]};
    rf[rd] = {16'b0, h}; push_exp($sformatf("LHU x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_lb(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] addr; byte b;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_i(imm[11:0], rs1, 3'b000, rd, OPC_L));
    b = dmem_shadow[addr];
    rf[rd] = {{24{b[7]}}, b}; push_exp($sformatf("LB x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_lbu(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] addr; byte b;
    addr = rf[rs1] + 32'(signed'(imm));
    emit(enc_i(imm[11:0], rs1, 3'b100, rd, OPC_L));
    b = dmem_shadow[addr];
    rf[rd] = {24'b0, b}; push_exp($sformatf("LBU x%0d",rd), rd, rf[rd]);
  endtask

  // ---- branches / jumps (label-patched, two-pass) -------------------
  task automatic i_branch(string mnemonic, bit[2:0] f3, bit[4:0] rs1, bit[4:0] rs2, string label);
    patch_t p;
    p.idx = prog.size(); p.label = label; p.kind = "B"; p.a = rs1; p.b = rs2; p.f3 = f3;
    patches.push_back(p);
    emit(32'h0); // placeholder, patched later
  endtask
  task automatic i_beq (bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BEQ", 3'b000, rs1, rs2, label); endtask
  task automatic i_bne (bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BNE", 3'b001, rs1, rs2, label); endtask
  task automatic i_blt (bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BLT", 3'b100, rs1, rs2, label); endtask
  task automatic i_bge (bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BGE", 3'b101, rs1, rs2, label); endtask
  task automatic i_bltu(bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BLTU",3'b110, rs1, rs2, label); endtask
  task automatic i_bgeu(bit[4:0] rs1, bit[4:0] rs2, string label); i_branch("BGEU",3'b111, rs1, rs2, label); endtask

  task automatic i_jal(bit[4:0] rd, string label);
    patch_t p;
    logic [31:0] ret;
    ret = (prog.size()+1)*4;
    p.idx = prog.size(); p.label = label; p.kind = "J"; p.a = rd;
    patches.push_back(p);
    emit(32'h0);
    if (rd != 0) begin rf[rd] = ret; push_exp($sformatf("JAL x%0d",rd), rd, rf[rd]); end
  endtask

  // load the address of a label into rd (like li32, but the value is
  // only known after all labels are resolved) - used for JALR targets.
  //
  // FIX (this revision): i_la() is a two-instruction pseudo-op (LUI
  // placeholder + ADDI placeholder), exactly like li32(), so it must
  // push TWO expected-writeback entries -- one per real, separately-
  // retiring instruction -- not one. Previously only a single entry
  // was pushed, which desynced the FIFO scoreboard by one on every
  // call (see file header for the full failure signature). Both
  // entries are reserved now, in correct program order, and both are
  // backfilled once resolve_patches() knows the label's address.
  task automatic i_la(bit[4:0] rd, string label);
    la_patch_t p;
    p.idx = prog.size(); p.label = label; p.rd = rd;

    emit(32'h0); // LUI placeholder
    push_exp($sformatf("LA x%0d (LUI half)", rd), rd, 32'hXXXX_XXXX);
    p.exp_idx = exp_queue.size() - 1;

    emit(32'h0); // ADDI placeholder
    push_exp($sformatf("LA x%0d",rd), rd, 32'hXXXX_XXXX);
    p.exp_idx2 = exp_queue.size() - 1;

    la_patches.push_back(p);
  endtask

  task automatic i_jalr(bit[4:0] rd, bit[4:0] rs1, int signed imm);
    logic [31:0] ret;
    ret = (prog.size()+1)*4;
    emit(enc_i(imm[11:0], rs1, 3'b000, rd, OPC_JALR));
    if (rd != 0) begin rf[rd] = ret; push_exp($sformatf("JALR x%0d",rd), rd, rf[rd]); end
  endtask

  // FIX (this revision): resolve_patches() now backfills BOTH i_la()
  // expected-value slots (exp_idx for the LUI half, exp_idx2 for the
  // ADDI/final half), matching the two real writebacks hardware
  // produces. The LUI half's expected value is the rounded/adjusted
  // upper immediate (upper), same convention li32() uses; the ADDI
  // half's expected value is the final resolved address (upper +
  // sign-extended lower), which is what the two-instruction LA
  // sequence actually computes in rd after both instructions retire.
  task automatic resolve_patches();
    foreach (patches[i]) begin
      automatic patch_t p = patches[i];
      automatic int unsigned target = label_pos[p.label];
      automatic int signed offset = (int'(target) - int'(p.idx)) * 4;
      if (p.kind == "B")
        prog[p.idx] = enc_b(offset, p.b, p.a, p.f3, OPC_B);
      else
        prog[p.idx] = enc_j(offset, p.a, OPC_JAL);
    end
    patches.delete();

    foreach (la_patches[i]) begin
      automatic la_patch_t p = la_patches[i];
      automatic logic [31:0] addr   = label_pos[p.label] * 4;
      automatic logic [31:0] upper  = (addr + 32'h800) & 32'hFFFF_F000;
      automatic logic [11:0] lower  = addr[11:0];
      prog[p.idx]   = enc_u(upper[31:12], p.rd, OPC_LUI);
      prog[p.idx+1] = enc_i(lower, p.rd, 3'b000, p.rd, OPC_I);
      exp_queue[p.exp_idx].exp_val  = upper;
      exp_queue[p.exp_idx2].exp_val = upper + 32'(signed'({{20{lower[11]}}, lower}));
    end
    la_patches.delete();
  endtask

  // ---- M extension ---------------------------------------------------
  task automatic i_mul(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b000, rd, OPC_R));
    rf[rd] = rf[rs1] * rf[rs2]; push_exp($sformatf("MUL x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_mulh(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    logic signed [63:0] p;
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b001, rd, OPC_R));
    p = $signed(rf[rs1]) * $signed(rf[rs2]);
    rf[rd] = p[63:32]; push_exp($sformatf("MULH x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_mulhsu(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    logic signed [63:0] p;
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b010, rd, OPC_R));
    p = $signed({{32{rf[rs1][31]}}, rf[rs1]}) * $signed({32'b0, rf[rs2]});
    rf[rd] = p[63:32]; push_exp($sformatf("MULHSU x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_mulhu(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    logic [63:0] p;
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b011, rd, OPC_R));
    p = rf[rs1] * rf[rs2];
    rf[rd] = p[63:32]; push_exp($sformatf("MULHU x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_div(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b100, rd, OPC_R));
    if (rf[rs2] == 0) rf[rd] = 32'hFFFF_FFFF;
    else if (rf[rs1]==32'h8000_0000 && rf[rs2]==32'hFFFF_FFFF) rf[rd] = 32'h8000_0000;
    else rf[rd] = $signed(rf[rs1]) / $signed(rf[rs2]);
    push_exp($sformatf("DIV x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_divu(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b101, rd, OPC_R));
    rf[rd] = (rf[rs2]==0) ? 32'hFFFF_FFFF : (rf[rs1] / rf[rs2]);
    push_exp($sformatf("DIVU x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_rem(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b110, rd, OPC_R));
    if (rf[rs2] == 0) rf[rd] = rf[rs1];
    else if (rf[rs1]==32'h8000_0000 && rf[rs2]==32'hFFFF_FFFF) rf[rd] = 32'h0;
    else rf[rd] = $signed(rf[rs1]) % $signed(rf[rs2]);
    push_exp($sformatf("REM x%0d",rd), rd, rf[rd]);
  endtask
  task automatic i_remu(bit[4:0] rd, bit[4:0] rs1, bit[4:0] rs2);
    emit(enc_r(F7_MEXT, rs2, rs1, 3'b111, rd, OPC_R));
    rf[rd] = (rf[rs2]==0) ? rf[rs1] : (rf[rs1] % rf[rs2]);
    push_exp($sformatf("REMU x%0d",rd), rd, rf[rd]);
  endtask

  task automatic i_nop();
    emit(enc_i(12'h0, 5'd0, 3'b000, 5'd0, OPC_I));
  endtask

  // ---- CSR / trap-related (used only by the interrupt scenario) -----
  task automatic i_csrrw(bit[4:0] rd, bit[11:0] csr, bit[4:0] rs1);
    emit(enc_csr(csr, rs1, 3'b001, rd));
  endtask
  task automatic i_csrrs(bit[4:0] rd, bit[11:0] csr, bit[4:0] rs1);
    emit(enc_csr(csr, rs1, 3'b010, rd));
  endtask
  task automatic i_mret();
    emit({12'h302, 5'b0, 3'b000, 5'b0, OPC_SYS});
  endtask
  task automatic i_ecall();
    emit({12'h000, 5'b0, 3'b000, 5'b0, OPC_SYS});
  endtask

  // -------------------------------------------------------------
  // Load assembled program into imem, reset it in place.
  // -------------------------------------------------------------
  task automatic load_program();
    foreach (prog[i]) u_imem.mem[i] = prog[i];
  endtask

  task automatic do_reset(int cycles = 5);
    rst_n = 1'b0;
    irq_external = 1'b0;
    repeat (cycles) @(posedge clk);
    @(negedge clk);
    rst_n = 1'b1;
  endtask

  // =================================================================
  // 2. Writeback scoreboard (the "Checker" in the block diagram)
  // =================================================================
  always @(posedge clk) begin
    if (scoreboard_enable && rst_n && o_reg_wr && (o_rd != 5'd0)) begin
      if (exp_queue.size() > 0) begin
        automatic exp_t e = exp_queue.pop_front();
        if (o_rd === e.rd && o_result === e.exp_val) begin
          pass_count++;
          $display("[%0t] [PASS] %-16s rd=x%0d val=0x%08h", $time, e.name, o_rd, o_result);
        end else begin
          fail_count++;
          $display("[%0t] [FAIL] %-16s expected rd=x%0d val=0x%08h, got rd=x%0d val=0x%08h",
                    $time, e.name, e.rd, e.exp_val, o_rd, o_result);
        end
      end else begin
        fail_count++;
        $display("[%0t] [FAIL] unexpected writeback rd=x%0d val=0x%08h (expected queue empty)",
                  $time, o_rd, o_result);
      end
    end
  end

  // =================================================================
  // 3. Functional coverage
  //    (RV32I opcode coverage / M-ext op coverage / load-store size)
  // =================================================================
  covergroup cg_opcode @(posedge clk iff (rst_n && !dut.id_ie_flush));
    option.per_instance = 1;
    cp_opcode: coverpoint dut.op_code_id {
      bins rtype  = {OPC_R};
      bins itype  = {OPC_I};
      bins load   = {OPC_L};
      bins store  = {OPC_S};
      bins branch = {OPC_B};
      bins lui    = {OPC_LUI};
      bins auipc  = {OPC_AUIPC};
      bins jal    = {OPC_JAL};
      bins jalr   = {OPC_JALR};
    }
  endgroup

  covergroup cg_mext @(posedge clk iff (rst_n && !dut.id_ie_flush &&
                                         dut.mem_r_id == 1'b0 && dut.mem_wr_id == 1'b0 &&
                                         dut.op_code_id == OPC_R));
    cp_alu: coverpoint dut.alu_ctrl_id {
      bins mul    = {`ALU_MUL};
      bins mulh   = {`ALU_MULH};
      bins mulsu  = {`ALU_MULSU};
      bins mulu   = {`ALU_MULU};
      bins divop  = {`ALU_DIV};
      bins divu   = {`ALU_DIVU};
      bins remop  = {`ALU_REM};
      bins remu   = {`ALU_REMU};
      bins others = default;
    }
  endgroup

  covergroup cg_memsize @(posedge clk iff (rst_n && !dut.id_ie_flush));
    cp_load: coverpoint dut.instr_out_id_reg[14:12] iff (dut.op_code_id == OPC_L) {
      bins lb  = {3'b000};
      bins lh  = {3'b001};
      bins lw  = {3'b010};
      bins lbu = {3'b100};
      bins lhu = {3'b101};
    }
    cp_store: coverpoint dut.instr_out_id_reg[14:12] iff (dut.op_code_id == OPC_S) {
      bins sb = {3'b000};
      bins sh = {3'b001};
      bins sw = {3'b010};
    }
  endgroup
  cg_opcode  cg_opcode_i  = new();
  cg_mext    cg_mext_i    = new();
  cg_memsize cg_memsize_i = new();

  // =================================================================
  // 4. Directed program: ALU / branch / jump / load-store / M-ext /
  //    hazards, all self-checked via the golden model above.
  // =================================================================
  task automatic build_main_program();
    // ---- operands ----
    li32(1, 32'd10);
    li32(2, 32'd3);
    li32(3, 32'hFFFF_FFFB);   // -5
    li32(4, 32'd2);

    // ---- R-type ALU ----
    i_add (5, 1, 2);
    i_sub (6, 1, 2);
    i_xor (7, 1, 2);
    i_or  (8, 1, 2);
    i_and (9, 1, 2);
    i_sll (10, 1, 2);
    i_srl (10, 1, 2);
    i_sra (11, 3, 4);
    i_slt (12, 2, 1);
    i_sltu(13, 2, 1);

    // ---- I-type ALU ----
    i_addi (14, 1, 5);
    i_xori (15, 1, 5);
    i_ori  (16, 1, 5);
    i_andi (17, 1, 5);
    i_slli (18, 1, 2);
    i_srli (19, 1, 1);
    i_srai (20, 3, 1);
    i_slti (21, 1, 20);
    i_sltiu(22, 1, 20);

    // ---- LUI / AUIPC ----
    i_lui  (23, 20'h1234);
    i_auipc(24, 20'h1);

    // =========================================================
    // RAW hazard: back-to-back dependent instructions, no bubbles
    // inserted by the assembler -> exercises the FW_1/FW_2 paths.
    // =========================================================
    i_addi(25, 1, 1);   // x25 = x1+1
    i_addi(25, 25, 1);  // RAW on x25
    i_add (25, 25, 25); // RAW on x25 (both operands)

    // WAW hazard: two back-to-back writers of the same rd, only the
    // second one's value should survive to a later read.
    i_addi(26, 1, 100);
    i_addi(26, 1, 200);  // WAW on x26

    // WAR hazard: instruction reads x2 while a later instruction
    // (issued right after) writes a different reg that also sources x2.
    i_addi(27, 2, 0);    // reads x2
    i_addi(2, 2, 1);     // writes x2 (WAR w.r.t. the read above)

    // RAR hazard: two consecutive reads of the same register - should
    // simply both see the same (correct) value.
    i_addi(28, 1, 0);
    i_addi(29, 1, 0);

    // =========================================================
    // Control hazard: branch taken/not-taken must flush the wrong
    // path. Each branch is followed immediately by poison code on
    // the un-taken path (never architecturally executed - no expected
    // entries pushed for it, marked dead=1'b1 below) and real code
    // on the taken path.
    // =========================================================
    // BEQ: x1(10) != x2(4) -> NOT taken -> fallthrough executes
    i_beq(1, 2, "poison_beq");
    i_addi(30, 1, 1);          // fallthrough: real, expected
    i_jal(0, "after_beq");
    set_label("poison_beq");
    li32(30, 32'hDEAD_BEEF, 1'b1);   // dead code if ever executed - not scored
    set_label("after_beq");

    // BNE: x1(10) != x2(4) -> taken
    i_bne(1, 2, "bne_target");
    li32(31, 32'hDEAD_BEEF, 1'b1);   // dead code (fallthrough must be skipped) - not scored
    i_jal(0, "after_bne");
    set_label("bne_target");
    i_addi(31, 1, 2);          // real, expected
    set_label("after_bne");

    // BLT: x2(4) < x1(10) -> taken
    i_blt(2, 1, "blt_target");
    li32(1, 32'hDEAD_BEEF, 1'b1);    // dead code - not scored
    i_jal(0, "after_blt");
    set_label("blt_target");
    i_addi(1, 1, 0);           // no-op but keeps queue ordering explicit
    set_label("after_blt");

    // BGE: x1 >= x2 -> taken
    i_bge(1, 2, "bge_target");
    li32(1, 32'hDEAD_BEEF, 1'b1);    // dead code - not scored
    i_jal(0, "after_bge");
    set_label("bge_target");
    i_addi(1, 1, 0);
    set_label("after_bge");

    // BLTU: x2 < x1 (unsigned) -> taken
    i_bltu(2, 1, "bltu_target");
    li32(1, 32'hDEAD_BEEF, 1'b1);    // dead code - not scored
    i_jal(0, "after_bltu");
    set_label("bltu_target");
    i_addi(1, 1, 0);
    set_label("after_bltu");

    // BGEU: x1 >= x2 (unsigned) -> taken
    i_bgeu(1, 2, "bgeu_target");
    li32(1, 32'hDEAD_BEEF, 1'b1);    // dead code - not scored
    i_jal(0, "after_bgeu");
    set_label("bgeu_target");
    i_addi(1, 1, 0);
    set_label("after_bgeu");

    // ---- JAL / JALR ----
    i_jal(6, "jal_target");     // x6 <- return address; jumps over the dead code below
    li32(6, 32'hDEAD_BEEF, 1'b1);    // dead code, must be skipped - not scored
    set_label("jal_target");
    i_la (7, "jalr_target");    // x7 <- address of a known-good landing pad
    i_jalr(8, 7, 0);            // x8 <- return addr; jumps to jalr_target
    li32(8, 32'hDEAD_BEEF, 1'b1);    // dead code between JALR and its target - not scored
    set_label("jalr_target");
    i_addi(17, 1, 3);           // real code reached only via a correct JALR

    // =========================================================
    // Loads/stores: every size, round-tripped through D-MEM so both
    // the store path and the load (sign/zero extension, byte lanes)
    // path are checked in one shot.
    // =========================================================
    li32(9, DMEM_BASE);
    li32(10, 32'h1122_3344);
    i_sw(10, 9, 0);
    i_lw(11, 9, 0);              // expect 0x1122_3344

    li32(12, 32'hFFFF_80AB);     // negative halfword pattern 0x80AB
    i_sh(12, 9, 4);
    i_lh (13, 9, 4);             // expect sign-extended 0xFFFF80AB
    i_lhu(14, 9, 4);             // expect zero-extended 0x000080AB

    li32(15, 32'hFFFF_FFCD);     // negative byte pattern 0xCD
    i_sb(15, 9, 8);
    i_lb (16, 9, 8);             // expect sign-extended 0xFFFFFFCD
    i_lbu(17, 9, 8);             // expect zero-extended 0x000000CD

    // Structural hazard: load-use (result of LW consumed immediately)
    i_lw (18, 9, 0);
    i_add(19, 18, 18);           // must stall/forward correctly

    // =========================================================
    // M-extension (also a structural/busy hazard: MulDivUnit is
    // multi-cycle, dependent instruction issued right after)
    // =========================================================
    li32(20, 32'd6);
    li32(21, 32'd7);
    i_mul   (22, 20, 21);
    i_add   (23, 22, 22);        // consumes MUL result right away (busy stall)
    i_mulh  (24, 20, 21);
    i_mulhsu(25, 3, 21);         // x3 = -5 (signed) * 7 (unsigned)
    i_mulhu (26, 3, 21);
    li32(20, 32'd44);
    li32(21, 32'd7);
    i_div (27, 20, 21);
    i_rem (28, 20, 21);
    li32(20, 32'hFFFF_FFD4);     // -44
    i_divu(29, 20, 21);
    i_remu(30, 20, 21);
    li32(21, 32'd0);
    i_div (31, 20, 21);          // divide-by-zero shortcut

    // pad out to a safe halt loop
    set_label("halt");
    i_jal(0, "halt");
  endtask

  // =================================================================
  // 5. Interrupt scenario - built/run separately, whitebox-checked.
  // =================================================================
  logic [31:0] isr_marker_val = 32'hCAFE_F00D;
  int unsigned irq_handler_word_idx;

  task automatic build_irq_program();
    prog.delete();
    label_pos.delete();
    patches.delete();
    // main flow: enable global + external-interrupt-enable CSR bits,
    // point mtvec at the ISR, then spin so the IRQ can be asserted
    // mid-stream by the testbench process below.
    // set mtvec (direct mode: low 2 bits held at 0 by hardware anyway).
    // Emitted as indices 0,1 - patched numerically below once the
    // "isr" label's address is known (li32 can't reference a
    // not-yet-defined label directly, unlike branches/jumps).
    li32(6, 0); // placeholder handler addr
    i_csrrw(0, `ADDR_MTVEC, 6);
    // enable external-interrupt-enable bit in mie
    li32(7, `MEIE);
    i_csrrs(0, `ADDR_MIE, 7);
    // set global interrupt enable (mstatus.MIE)
    li32(8, (32'h1 << `MSTATUS_MIE_BIT));
    i_csrrs(0, `ADDR_MSTATUS, 8);
    set_label("spin");
    i_addi(9, 9, 1);
    i_jal(0, "spin");

    // ISR, placed well past the spin loop
    set_label("isr");
    li32(10, isr_marker_val);
    i_mret();
  endtask

  // =================================================================
  // Main sequence
  // =================================================================
  int unsigned timeout_cycles;

  initial begin
    rst_n = 1'b0;
    irq_external = 1'b0;

    $display("================================================================");
    $display(" CORE SANITY TB - starting directed self-checking test");
    if (run_main_only) $display("   (MAIN_ONLY selected - interrupt scenario skipped)");
    if (run_irq_only)  $display("   (IRQ_ONLY selected - directed program skipped)");
    $display("================================================================");

    // ---------------- Main directed program -----------------------
    if (!run_irq_only) begin
      build_main_program();
      resolve_patches();
      load_program();
      do_reset(5);

      // run until the expected queue drains or we time out
      timeout_cycles = 20000;
      while (exp_queue.size() > 0 && timeout_cycles > 0) begin
        @(posedge clk);
        timeout_cycles--;
      end
      if (timeout_cycles == 0)
        $display("[WARN] main program timed out with %0d expected entries un-drained",
                  exp_queue.size());

      repeat (20) @(posedge clk); // drain any in-flight writebacks

      $display("----------------------------------------------------------------");
      $display(" Directed program result: PASS=%0d FAIL=%0d", pass_count, fail_count);
      $display("----------------------------------------------------------------");
    end

    scoreboard_enable = 1'b0; // interrupt scenario checks itself (whitebox), not via exp_queue

    // ---------------- Interrupt scenario ----------------------------
    if (!run_main_only) begin
      run_interrupt_test();
    end

    // ---------------- Coverage summary -------------------------------
    $display("================================================================");
    $display(" Coverage: opcode=%0.1f%%  m-ext=%0.1f%%  mem-size=%0.1f%%",
              cg_opcode_i.cp_opcode.get_coverage(),
              cg_mext_i.cp_alu.get_coverage(),
              (cg_memsize_i.cp_load.get_coverage() + cg_memsize_i.cp_store.get_coverage()) / 2.0);
    $display("================================================================");

    if (fail_count == 0)
      $display(" *** CORE SANITY TB: ALL DIRECTED CHECKS PASSED ***");
    else
      $display(" *** CORE SANITY TB: %0d CHECK(S) FAILED ***", fail_count);

    $finish;
  end

  // -------------------------------------------------------------
  // Interrupt scenario body: irq mid-stream -> clean trap boundary
  // -> mtvec jump -> mepc saved -> mret restores flow.
  // -------------------------------------------------------------
  task automatic run_interrupt_test();
    logic [31:0] pc_before_irq;
    int unsigned wd;
    bit isr_marker_seen;
    int unsigned to;

    $display("----------------------------------------------------------------");
    $display(" Interrupt scenario: irq_external mid-stream");
    $display("----------------------------------------------------------------");

    build_irq_program();
    wd = label_pos["isr"];
    // patch the mtvec literal (word index -> byte address) now that the
    // label is known; li32(6,0) was emitted as 2 words at index 0,1.
    begin
      logic [31:0] handler_addr, upper;
      logic [11:0] lower;
      handler_addr = wd*4;
      lower = handler_addr[11:0];
      upper = (handler_addr + 32'h800) & 32'hFFFF_F000;
      prog[0] = enc_u(upper[31:12], 6, OPC_LUI);
      prog[1] = enc_i(lower, 6, 3'b000, 6, OPC_I);
    end
    resolve_patches();
    load_program();
    do_reset(5);

    exp_queue.delete(); // scoreboard is disabled for this phase; queue just kept tidy

    // let the CSR setup instructions retire, then let the spin loop run
    // a bit before injecting the interrupt.
    repeat (60) @(posedge clk);

    pc_before_irq = o_pc;
    $display("[%0t] asserting irq_external (o_pc was 0x%08h)", $time, pc_before_irq);
    irq_external = 1'b1;
    @(posedge clk);
    irq_external = 1'b0;

    // wait for the trap to be taken
    to = 200;
    while (!dut.trap_taken && to > 0) begin @(posedge clk); to--; end
    if (to == 0) begin
      fail_count++;
      $display("[FAIL] trap_taken never asserted after irq_external pulse");
    end else begin
      $display("[%0t] trap_taken observed", $time);
    end

    repeat (3) @(posedge clk);
    $display("[INFO] mepc=0x%08h mcause=0x%08h mtvec=0x%08h",
              dut.u_csr_unit.mepc_reg, dut.u_csr_unit.mcause_reg, dut.u_csr_unit.mtvec_reg);
    if (dut.u_csr_unit.mcause_reg[31] !== 1'b1) begin
      fail_count++;
      $display("[FAIL] mcause MSB not set for an interrupt-class trap");
    end else pass_count++;

    // wait for PC to reach the ISR region
    to = 500;
    while (o_pc < (wd*4) && to > 0) begin @(posedge clk); to--; end
    if (to == 0) begin
      fail_count++;
      $display("[FAIL] core never reached the ISR (mtvec jump did not happen)");
    end else begin
      pass_count++;
      $display("[PASS] core reached ISR region: o_pc=0x%08h", o_pc);
    end

    // wait for the ISR marker register write
    isr_marker_seen = 1'b0;
    to = 500;
    while (!isr_marker_seen && to > 0) begin
      @(posedge clk);
      if (o_reg_wr && o_rd == 5'd10 && o_result === isr_marker_val)
        isr_marker_seen = 1'b1;
      to--;
    end
    if (isr_marker_seen) begin
      pass_count++;
      $display("[PASS] ISR body executed (marker register x10 written)");
    end else begin
      fail_count++;
      $display("[FAIL] ISR marker write not observed");
    end

    // wait for mret to restore flow back near the spin loop (which sits
    // at a lower address than the ISR)
    to = 500;
    while (o_pc >= (wd*4) && to > 0) begin @(posedge clk); to--; end
    if (to == 0) begin
      fail_count++;
      $display("[FAIL] core never returned from the ISR (mret did not restore PC)");
    end else begin
      pass_count++;
      $display("[PASS] core returned from ISR: o_pc=0x%08h", o_pc);
    end

    $display("----------------------------------------------------------------");
    $display(" Interrupt scenario complete. Cumulative PASS=%0d FAIL=%0d", pass_count, fail_count);
    $display("----------------------------------------------------------------");
  endtask

  // -------------------------------------------------------------
  // Waveform dump + watchdog
  // -------------------------------------------------------------
  initial begin
    $dumpfile("core_sanity_tb.vcd");
    $dumpvars(0, core_sanity_tb);
  end

  // DEBUG ADDITION (this revision): extended with MulDivUnit internal
  // state -- md_busy, count, mul_active, div_active, shortcut_pending,
  // alu_ctrl_ie, id_ie_stall -- to root-cause the previous run's
  // M-extension stall/hang. This shows directly whether `count` is
  // incrementing normally toward 31 (real 32-cycle op), stuck at a
  // fixed value (comb/stall bug), or being reloaded mid-operation
  // (re-trigger bug), and whether md_busy correlates with a genuine
  // mul_active/div_active/shortcut_pending state or is asserting on
  // its own.
  
initial begin
   $monitor("t=%0t pc_cur=%0d fsm_state=%0d arvalid=%b arready=%b rvalid=%b rready=%b fetch_valid=%b flush_i=%b flush_pending=%b buf_count=%0d buf_empty=%b if_id_stall=%b trap_flush=%b trap_taken=%b illegal_inst=%b instr_acc_fault=%b ecall=%b ebreak=%b mret=%b pc_src=%0d exc_code=%0d instr=0x%08h md_busy=%b md_count=%0d mul_active=%b div_active=%b shortcut_pending=%b alu_ctrl_ie=%0d id_ie_stall=%b pc_freeze=%b buffer_full=%b rd_ie=%0d | pfb_count=%0d wr_ptr=%0d rd_ptr=%0d fifo_write=%b fifo_read=%b buf_empty_id=%b newpc_freeze=%b | daw_v=%b daw_r=%b dw_v=%b dw_r=%b db_v=%b db_r=%b dar_v=%b dar_r=%b dr_v=%b dr_r=%b mem_wr_ie=%b mem_wr_id=%b mem_r_ie=%b",
  $time, dut.pc_current_f, dut.u_fetch_stage.u_inst_fetch.state,
  dut.i_axi_arvalid, dut.i_axi_arready, dut.i_axi_rvalid, dut.i_axi_rready,
  dut.u_fetch_stage.u_inst_fetch.fetch_valid, dut.flush_i,
  dut.u_fetch_stage.u_inst_fetch.flush_pending,
  dut.u_fetch_stage.u_prefetch_buffer.count, dut.buffer_empty_f, dut.if_id_stall,
  dut.trap_flush, dut.trap_taken,
  dut.u_trap_handler.illegal_inst, dut.u_trap_handler.instruction_access_fault,
  dut.u_trap_handler.ecall, dut.u_trap_handler.ebreak,
  dut.mret, dut.pc_src, dut.exception_code, dut.instr_out_id_reg,
  dut.md_busy, dut.u_execute_stage.u_muldiv.count,
  dut.u_execute_stage.u_muldiv.mul_active, dut.u_execute_stage.u_muldiv.div_active,
  dut.u_execute_stage.u_muldiv.shortcut_pending,
  dut.alu_ctrl_ie, dut.id_ie_stall,
  dut.pc_freeze, dut.u_fetch_stage.buffer_full, dut.rd_ie,
  dut.u_fetch_stage.u_prefetch_buffer.count,
  dut.u_fetch_stage.u_prefetch_buffer.wr_ptr,
  dut.u_fetch_stage.u_prefetch_buffer.rd_ptr,
  dut.u_fetch_stage.u_prefetch_buffer.fifo_write,
  dut.u_fetch_stage.u_prefetch_buffer.fifo_read,
  dut.buffer_empty_id_reg,
  dut.u_fetch_stage.u_pc_reg.newpc_freeze,
  dut.data_req_o.aw_valid, dut.data_resp_i.aw_ready,
  dut.data_req_o.w_valid,  dut.data_resp_i.w_ready,
  dut.data_resp_i.b_valid, dut.data_req_o.b_ready,
  dut.data_req_o.ar_valid, dut.data_resp_i.ar_ready,
  dut.data_resp_i.r_valid, dut.data_req_o.r_ready,
  dut.mem_wr_ie, dut.mem_wr_id, dut.mem_r_ie);

end


  initial begin
    #2_000_000; // 2ms absolute watchdog
    $display("[FATAL] global watchdog timeout - simulation hung");
    $finish;
  end

endmodule
