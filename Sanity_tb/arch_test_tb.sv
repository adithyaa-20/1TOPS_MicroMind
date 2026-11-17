// =====================================================================
// arch_test_tb.sv
//
// Generic riscv-arch-test loader testbench for RiscvTop.
// Unlike core_sanity_tb (self-generating directed program + golden
// scoreboard), this TB loads a precompiled test image from disk,
// runs until a tohost write is observed, then dumps the signature
// region to a text file in Spike's +signature format (one 8-hex-digit
// word per line) so it can be diffed directly against the reference.
//
// Plusargs (all required unless noted):
//   +IMEM_HEX=<path>   $readmemh image for the IMEM window (0x0000_0000)
//   +DMEM_HEX=<path>   $readmemh image for the DMEM window (0x0020_0000)
//   +SIG_START=<hex>   byte address of begin_signature (absolute)
//   +SIG_END=<hex>     byte address of end_signature (absolute)
//   +SIGNATURE=<path>  output file to write the signature into
//   +TRACE_LOG=<path>  (optional) commit-log trace, one retired
//                      register write per line: "<pc> <rd> <result>"
//                      used for riscv-dv instruction-trace comparison
// =====================================================================

`timescale 1ns/1ps
`include "header.vh"

module arch_test_tb;
  import core_memory_pkg::*;

  localparam real CLK_PERIOD = 10.0;
  logic clk, rst_n;
  initial clk = 1'b0;
  always #(CLK_PERIOD/2.0) clk = ~clk;

  logic irq_external, irq_timer, irq_software;
  assign irq_external = 1'b0;
  assign irq_timer    = 1'b0;
  assign irq_software = 1'b0;

  axi_lite_req_t  instr_req;
  axi_lite_resp_t instr_resp;
  axi_lite_req_t  data_req;
  axi_lite_resp_t data_resp;

  logic        o_reg_wr;
  logic [4:0]  o_rd;
  logic [31:0] o_result;
  logic [31:0] o_pc;

  localparam logic [31:0] IMEM_BASE = 32'h0000_0000;
  localparam logic [31:0] DMEM_BASE = 32'h0020_0000;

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

  imem_model #(.MEM_DEPTH(524288), .BASE_ADDR(IMEM_BASE)) u_imem (
      .clk(clk), .rst_n(rst_n),
      .s_arvalid(instr_req.ar_valid), .s_arready(instr_resp.ar_ready),
      .s_araddr(instr_req.ar.addr),
      .s_rvalid(instr_resp.r_valid), .s_rready(instr_req.r_ready),
      .s_rdata(instr_resp.r.data), .s_rresp(instr_resp.r.resp)
  );

  dmem_model #(.MEM_DEPTH(32768), .BASE_ADDR(DMEM_BASE)) u_dmem (
      .clk(clk), .rst_n(rst_n),
      .s_awvalid(data_req.aw_valid), .s_awready(data_resp.aw_ready),
      .s_awaddr(data_req.aw.addr),
      .s_wvalid(data_req.w_valid), .s_wready(data_resp.w_ready),
      .s_wdata(data_req.w.data), .s_wstrb(data_req.w.strb),
      .s_bvalid(data_resp.b_valid), .s_bready(data_req.b_ready),
      .s_bresp(data_resp.b.resp),
      .s_arvalid(data_req.ar_valid), .s_arready(data_resp.ar_ready),
      .s_araddr(data_req.ar.addr),
      .s_rvalid(data_resp.r_valid), .s_rready(data_req.r_ready),
      .s_rdata(data_resp.r.data), .s_rresp(data_resp.r.resp)
  );

  // -------------------------------------------------------------
  // TEMP DEBUG: monitor every DMEM write commit, hierarchically
  // tapping u_dmem's internal latches. Remove once the tohost
  // value mismatch (0xfffff86b vs expected gp=1) is root-caused.
  // DISABLED: fired every cycle, dominated log size / wall-clock time.
  // -------------------------------------------------------------
  always @(posedge clk) begin
    if (u_dmem.waddr_got && u_dmem.wdata_got) begin
      	 $display("[DMEM_WR] t=%0t addr=0x%08h data=0x%08h strb=%b",
                $time, u_dmem.waddr_latch, u_dmem.wdata_latch, u_dmem.wstrb_latch);
    end
  end

  // -------------------------------------------------------------
  // Load images + drive reset
  // -------------------------------------------------------------
  string imem_hex, dmem_hex, sig_path, trace_path;
  logic [31:0] sig_start, sig_end, tohost_addr;
  int unsigned timeout_cycles;
  int trace_fd;
  bit trace_enabled;

  initial begin
    rst_n = 1'b0;

    if (!$value$plusargs("IMEM_HEX=%s", imem_hex)) begin
      $display("[FATAL] +IMEM_HEX=<path> not provided"); $finish;
    end
    if (!$value$plusargs("DMEM_HEX=%s", dmem_hex)) begin
      $display("[FATAL] +DMEM_HEX=<path> not provided"); $finish;
    end
    if (!$value$plusargs("SIG_START=%h", sig_start)) begin
      $display("[FATAL] +SIG_START=<hex> not provided"); $finish;
    end
    if (!$value$plusargs("TOHOST_ADDR=%h", tohost_addr)) begin
      $display("[FATAL] +TOHOST_ADDR=<hex> not provided"); $finish;
    end
    if (!$value$plusargs("SIG_END=%h", sig_end)) begin
      $display("[FATAL] +SIG_END=<hex> not provided"); $finish;
    end
    if (!$value$plusargs("SIGNATURE=%s", sig_path)) begin
      $display("[FATAL] +SIGNATURE=<path> not provided"); $finish;
    end

    trace_enabled = $value$plusargs("TRACE_LOG=%s", trace_path);
    if (trace_enabled) begin
      trace_fd = $fopen(trace_path, "w");
      if (trace_fd == 0) begin
        $display("[FATAL] could not open %s for writing", trace_path);
        $finish;
      end
      $display("[INFO] commit-log trace enabled -> %s", trace_path);
    end

    $readmemh(imem_hex, u_imem.mem);
    $readmemh(dmem_hex, u_dmem.mem);
    $readmemh(imem_hex, u_dmem.rom);   // code window visible to data loads
     // TEMP DEBUG: dump raw post-load memory state around the
    // mtrap_sigptr region, before reset deasserts / before the
    // core executes anything. Remove once root-caused.
    $display("[POSTLOAD_DUMP] dumping u_dmem.mem[158:180] immediately after $readmemh");
    for (int dbg_i = 158; dbg_i <= 180; dbg_i++) begin
      $display("[POSTLOAD_DUMP] mem[%0d] (addr=0x%08h) = %08h",
                dbg_i, DMEM_BASE + (dbg_i*4), u_dmem.mem[dbg_i]);
    end
    repeat (5) @(posedge clk);
    @(negedge clk);
    rst_n = 1'b1;

    // ---- run until tohost write observed, or timeout ----
    if (!$value$plusargs("TIMEOUT=%d", timeout_cycles)) timeout_cycles = 5000000;
    while (u_dmem.mem[(tohost_addr - DMEM_BASE) >> 2] == 32'h0 && timeout_cycles > 0) begin
      @(posedge clk);
      timeout_cycles--;
    end

    if (timeout_cycles == 0) begin
      $display("[FATAL] watchdog timeout - tohost never written");
      $finish;
    end

    $display("[INFO] tohost write observed, value=0x%08h at t=%0t",
              u_dmem.mem[(tohost_addr - DMEM_BASE) >> 2], $time);
    repeat (10) @(posedge clk); // drain any in-flight writebacks

    dump_signature();
    $finish;
  end

  // -------------------------------------------------------------
  // Dump [SIG_START, SIG_END) from DMEM in Spike's +signature format:
  // one 8-hex-digit word per line, no 0x prefix.
  // -------------------------------------------------------------
  task automatic dump_signature();
    int fd;
    logic [31:0] word_idx;
    fd = $fopen(sig_path, "w");
    if (fd == 0) begin
      $display("[FATAL] could not open %s for writing", sig_path);
      $finish;
    end
    word_idx = (sig_start - DMEM_BASE) >> 2;
    while ((word_idx << 2) + DMEM_BASE < sig_end) begin
      $fwrite(fd, "%08h\n", u_dmem.mem[word_idx]);
      word_idx = word_idx + 1;
    end
    $fclose(fd);
    $display("[INFO] signature written to %s", sig_path);
  endtask

  initial begin
    #2_500_000;
    $display("[FATAL] global watchdog timeout - simulation hung");
    dump_signature(); 
    $finish;
  end

  // -------------------------------------------------------------
  // Commit-log trace monitor (optional, only active with +TRACE_LOG=<path>)
  // One line per retired instruction that writes a register:
  //   <pc_hex> <rd_dec> <result_hex>
  // Matches riscv-dv's expected commit-trace granularity for
  // instr_trace_compare.py after conversion to its CSV schema.
  // Already gated behind trace_enabled -- left as-is, opt-in only.
  // -------------------------------------------------------------
  always @(negedge clk) begin
    if (trace_enabled && rst_n) begin
      $fwrite(trace_fd, "t=%0t wr=%0b pc=%08h rd=%0d res=%08h exc=%0b exccode=%0d irq=%0b trapflush=%0b trap_taken=%0b\n", $time, o_reg_wr, o_pc, o_rd, o_result, dut.exception_taken, dut.exception_code, dut.interrupt_taken, dut.trap_flush, dut.trap_taken);
    end
  end

  // DISABLED: fired every cycle a trap was taken; noisy during privilege
  // debugging. Re-enable by uncommenting if you need to trace trap entry
  // timing again.
  always @(posedge clk) begin
    if (dut.trap_taken) begin
      // DISABLED_TRACE: $display("[TRAP] t=%0t trap_pc=0x%08h mtvec_reg=0x%08h exception_code=%0d",
      //           $time, dut.trap_pc, dut.u_csr_unit.mtvec_reg, dut.exception_code);
    end
  end

  // Kept: only fires when mtvec_reg actually changes value (rare), so it
  // stays cheap and useful for debugging the CSR write-after-write hazard.
  logic [31:0] mtvec_prev;
  initial mtvec_prev = 32'h0;
  always @(negedge clk) begin
      if (rst_n && dut.u_csr_unit.mtvec_reg !== mtvec_prev) begin
          $display("[MTVEC_CHANGE] t=%0t old=0x%08h new=0x%08h pc_ie=%08h csr_enable_commit=%b csr_addr=%03h op_code_ie=%h fn_3_ie=%h rd_1_id=%08h",
                    $time, mtvec_prev, dut.u_csr_unit.mtvec_reg,
                    dut.pc_out_ie, dut.csr_enable_commit, dut.csr_addr,
                    dut.op_code_ie, dut.fn_3_ie, dut.rd_1_id);
          mtvec_prev = dut.u_csr_unit.mtvec_reg;
      end
  end
  // TEMP DEBUG: catch the exact cycle+value that corrupts mtrap_sigptr's
// first 16 words (mem[161] through mem[176], addr 0x284-0x2C0).
// Remove once root-caused.
logic [31:0] sigwatch_prev [161:176];
initial begin
  for (int k = 161; k <= 176; k++) sigwatch_prev[k] = 32'hdeadbeef;
end
always @(posedge clk) begin
  for (int k = 161; k <= 176; k++) begin
    if (u_dmem.mem[k] !== sigwatch_prev[k]) begin
      $display("[SIGWATCH] t=%0t mem[%0d] (addr=0x%08h) changed %08h -> %08h  (waddr_got=%b wdata_got=%b waddr_latch=%08h wdata_latch=%08h wstrb_latch=%b)",
                $time, k, DMEM_BASE + k*4, sigwatch_prev[k], u_dmem.mem[k],
                u_dmem.waddr_got, u_dmem.wdata_got, u_dmem.waddr_latch,
                u_dmem.wdata_latch, u_dmem.wstrb_latch);
      sigwatch_prev[k] = u_dmem.mem[k];
    end
  end
end

  // DISABLED: fired every cycle dut.csr_enable was high.
  always @(posedge clk) begin
    if (dut.csr_enable) begin
      // DISABLED_TRACE: $display("[CSR_RD] t=%0t pc=%08h csr_addr=0x%03h rdata=0x%08h rd=%0d",
      //           $time, o_pc, dut.csr_addr, dut.csr_rdata, o_rd);
    end
  end

  // TEMP DEBUG: change-detect PC trace -- only fires when pc_out_ie
  // actually advances, so a hung pipeline produces ONE line instead of
  // an unbounded flood. Remove once the widespread hang is root-caused.
  logic [31:0] pc_out_ie_prev;
  initial pc_out_ie_prev = 32'hFFFF_FFFF;
  always @(posedge clk) begin
    if (rst_n && dut.pc_out_ie !== pc_out_ie_prev) begin
      $display("[PC_CHANGE] t=%0t pc_out_ie=%08h op_code_ie=%02h reg_wr_commit=%b id_ie_stall=%b if_id_stall=%b stall_d=%b stall_i=%b md_busy=%b buffer_empty=%b trap_taken=%b",
                $time, dut.pc_out_ie, dut.op_code_ie, dut.reg_wr_commit,
                dut.id_ie_stall, dut.if_id_stall, dut.stall_d, dut.stall_i,
                dut.md_busy, dut.buffer_empty_f, dut.trap_taken);
      pc_out_ie_prev <= dut.pc_out_ie;
    end
  end

  // DISABLED: fired every clock cycle unconditionally -- this was by far
  // the largest contributor to per-test log size and wall-clock slowdown.
  always @(posedge clk) begin
      if (rst_n) begin
          // DISABLED_TRACE: $display(
          //     "[TRACE] t=%0t PC=%08h ARV=%b ARR=%b ARADDR=%08h RVALID=%b RREADY=%b RDATA=%08h",
          //     $time,
          //     dut.pc_current_f,
          //     instr_req.ar_valid,
          //     instr_resp.ar_ready,
          //     instr_req.ar.addr,
          //     instr_resp.r_valid,
          //     instr_req.r_ready,
          //     instr_resp.r.data
          // );
      end
  end

  // add near your existing trace point in arch_test_tb.sv
  // DISABLED: fired every cycle a CSRRW was in ID.
  always @(posedge clk) begin
      if (dut.u_decode_stage.op_code_id == 7'b1110011 &&  // OPCODE_SYSTEM
          dut.u_decode_stage.fn_3_id == 3'b001) begin      // CSRRW
          // DISABLED_TRACE: $display("[CSRRW] t=%0t rs_1_field=%0d rd_field=%0d rd_1_id=%h csr_addr=%h csr_enable=%b if_id_stall=%b rd_ie=%0d",
          //           $time,
          //           dut.instr_19_15,
          //           dut.u_decode_stage.rd,
          //           dut.rd_1_id,
          //           dut.csr_addr,
          //           dut.csr_enable,
          //           dut.if_id_stall,
          //           dut.rd_ie);
      end
  end
  // -------------------------------------------------------------
// TEMP DEBUG: trace t2 (x7) around the CSRRW mtvec,t1 / CSRR
// t3,mtvec / CSRW mtvec,t2 sequence that corrupts mtvec on the
// third instruction. Scoped to the failing window so it stays
// cheap. Remove once root-caused.
// -------------------------------------------------------------
always @(negedge clk) begin
  if (rst_n && $time >= 800 && $time <= 1600) begin
    $display("[T2_TRACE] t=%0t rs1=%0d rs2=%0d rd_1_id=%08h rd_2_id=%08h csr_en=%b csr_addr=%03h if_id_stall=%b id_ie_stall=%b id_ie_flush=%b reg_wr_commit=%b rd_ie=%0d result=%08h fw_1=%b fw_2=%b",
          $time, dut.instr_19_15, dut.instr_24_20, dut.rd_1_id, dut.rd_2_id,
          dut.csr_enable, dut.csr_addr, dut.if_id_stall, dut.id_ie_stall,
          dut.id_ie_flush, dut.reg_wr_commit, dut.rd_ie, dut.result,
          dut.fw_1, dut.fw_2);   
                    
  end
end

// Fires exactly when something commits INTO t2 (x7) -- tells you
// the value and cycle t2 actually got written, so you can compare
// against what 0x19c's rd_1_id read for rs1==7 afterward.
// was: always @(posedge clk)
always @(negedge clk) begin
    if (rst_n && dut.u_csr_unit.mtvec_reg !== mtvec_prev) begin
        $display("[MTVEC_CHANGE] t=%0t old=0x%08h new=0x%08h pc_ie=%08h csr_enable_commit=%b csr_addr=%03h op_code_ie=%h fn_3_ie=%h rd_1_id=%08h",
                  $time, mtvec_prev, dut.u_csr_unit.mtvec_reg,
                  dut.pc_out_ie, dut.csr_enable_commit, dut.csr_addr,
                  dut.op_code_ie, dut.fn_3_ie, dut.rd_1_id);
        mtvec_prev = dut.u_csr_unit.mtvec_reg;
    end
end

// was: always @(posedge clk)
always @(negedge clk) begin
  if (rst_n && dut.csr_enable && dut.op_code_id == 7'b1110011) begin
    $display("[CSR_COMMIT_CHECK] t=%0t pc_id=%08h csr_addr=%03h if_id_stall=%b rd_1_id=%08h",
              $time, dut.pc_out_id_reg, dut.csr_addr, dut.if_id_stall, dut.rd_1_id);
  end
end
// TEMP DEBUG: raw signal dump immediately after the widespread post-0x128
// freeze point. Scoped tight so it stays cheap. Remove once root-caused.
always @(negedge clk) begin
  if (rst_n && $time >= 12860000 && $time <= 12920000) begin
    $display("[FREEZE_TRACE] t=%0t pc_current=%08h stall_i=%b stall_d=%b if_id_stall=%b id_ie_stall=%b pc_freeze=%b buffer_empty=%b buffer_full=%b i_arvalid=%b i_arready=%b i_rvalid=%b i_rready=%b fetch_valid=%b op_code_id=%02h csr_enable=%b csr_enable_ie=%b trap_flush=%b branch_taken=%b pc_src=%0d",
              $time, dut.pc_current_f, dut.stall_i, dut.stall_d,
              dut.if_id_stall, dut.id_ie_stall, dut.pc_freeze,
              dut.buffer_empty_f, dut.u_fetch_stage.buffer_full,
              dut.i_axi_arvalid, dut.i_axi_arready,
              dut.i_axi_rvalid, dut.i_axi_rready,
              dut.u_fetch_stage.u_inst_fetch.fetch_valid,
              dut.op_code_id, dut.csr_enable, dut.csr_enable_ie_haz,
              dut.trap_flush, dut.branch_taken_o, dut.pc_src);
  end
end
always @(negedge clk) begin
  if (rst_n && $time >= 12800000 && $time <= 13200000) begin
    $display("[FREEZE_TRACE] t=%0t pc_current=%08h pc_src=%0d trap_pc=%08h mtvec=%08h stall_i=%b if_id_stall=%b id_ie_stall=%b pc_freeze=%b buffer_empty=%b i_arvalid=%b i_arready=%b i_rvalid=%b fetch_valid=%b trap_taken=%b trap_flush=%b",
              $time, dut.pc_current_f, dut.pc_src, dut.trap_pc,
              dut.u_csr_unit.mtvec_reg, dut.stall_i, dut.if_id_stall,
              dut.id_ie_stall, dut.pc_freeze, dut.buffer_empty_f,
              dut.i_axi_arvalid, dut.i_axi_arready, dut.i_axi_rvalid,
              dut.u_fetch_stage.u_inst_fetch.fetch_valid,
              dut.trap_taken, dut.trap_flush);
  end
end
always @(posedge clk) begin
  if (rst_n && dut.pc_out_id_reg == 32'h0000025c)
    $display("[SWAP_TRACE] t=%0t pc=25c rd_1_id(sp)=%08h csr_addr=%03h mscratch_before=%08h if_id_stall=%b",
              $time, dut.rd_1_id, dut.csr_addr, dut.u_csr_unit.mscratch_reg, dut.if_id_stall);
  if (rst_n && dut.pc_out_ie == 32'h0000033c)
    $display("[T1_LOAD] t=%0t pc=33c load_data(t1)=%08h sp_used_for_addr=?", $time, dut.load_data);
end
always @(posedge clk) begin
  if (rst_n && dut.pc_out_ie == 32'h00000348)   // sub t2,t6,t3
    $display("[SUB_TRACE] t=%0t data_1=%08h data_2=%08h fw_1=%b fw_2=%b alu_result=%08h rd_ie=%0d",
              $time, dut.u_execute_stage.data_1, dut.u_execute_stage.data_2,
              dut.fw_1_ie, dut.fw_2_ie, dut.u_execute_stage.alu_result, dut.rd_ie);
  if (rst_n && dut.pc_out_ie == 32'h00000350)   // sw t2,0(t1)
    $display("[SW_TRACE] t=%0t alu_result(addr)=%08h rd_2_ie(data)=%08h data_2_fw2=%08h fw_2=%b",
              $time, dut.u_execute_stage.alu_result, dut.rd_2_ie,
              dut.u_execute_stage.data_2_fw2, dut.fw_2_ie);
end
always @(posedge clk) begin
  if (rst_n && dut.reg_wr_commit && (dut.rd_ie == 5'd31 || dut.rd_ie == 5'd28))
    $display("[GPR_COMMIT] t=%0t pc_ie=%08h rd=%0d result=%08h",
              $time, dut.pc_out_ie, dut.rd_ie, dut.result);

  if (rst_n && dut.pc_out_id_reg >= 32'h00000338 && dut.pc_out_id_reg <= 32'h00000350)
    $display("[SEQ_TRACE] t=%0t pc_id=%08h rs1=%0d rs2=%0d rd_1_id=%08h rd_2_id=%08h fw_1=%b fw_2=%b use_rs1=%b use_rs2=%b if_id_stall=%b id_ie_stall=%b id_ie_flush=%b",
              $time, dut.pc_out_id_reg, dut.instr_19_15, dut.instr_24_20,
              dut.rd_1_id, dut.rd_2_id, dut.fw_1, dut.fw_2,
              dut.use_rs1, dut.use_rs2, dut.if_id_stall, dut.id_ie_stall, dut.id_ie_flush);
end
always @(posedge clk) begin
	if (rst_n && dut.trap_taken && dut.pc_out_ie == 32'h00000324)
  $display("[JALR_TRAP] t=%0t pc_ie=%08h exception_taken=%b exception_code=%08h trap_pc=%08h reg_wr_commit=%b rd_ie=%0d result=%08h",
            $time, dut.pc_out_ie, dut.exception_taken, dut.exception_code, dut.trap_pc,
            dut.reg_wr_commit, dut.rd_ie, dut.result);
    end
always @(posedge clk) begin
  if (rst_n && dut.pc_out_id_reg == 32'h00000320)
    $display("[DISPATCH_SETUP] t=%0t pc_id=%08h rs1=%0d rs2=%0d rd_1_id=%08h rd_2_id=%08h",
              $time, dut.pc_out_id_reg, dut.instr_19_15, dut.instr_24_20,
              dut.rd_1_id, dut.rd_2_id);
  if (rst_n && dut.pc_out_ie == 32'h00000324)
    $display("[JALR_OPERANDS] t=%0t pc_ie=%08h rs1_val=%08h",
              $time, dut.pc_out_ie, dut.rd_1_ie);
end
always @(posedge clk) begin
  if (rst_n && dut.reg_wr_commit && dut.rd_ie == 5'd30)
    $display("[T5_COMMIT] t=%0t pc_ie=%08h result=%08h", $time, dut.pc_out_ie, dut.result);
end
always @(posedge clk) begin
  if (rst_n && dut.trap_taken && $time < 100000)
    $display("[TRAPCHK] t=%0t exc=%b code=%0d irq=%b pc_loc=%08h mtval=%08h | pc_ie=%08h pc_id=%08h | ill=%b ecall=%b ebreak=%b mis_ld=%b mis_st=%b ld_f=%b st_f=%b inst_mis=%b",
      $time, dut.exception_taken, dut.exception_code, dut.interrupt_taken,
      dut.pc_location, dut.mtval_data, dut.pc_out_ie, dut.pc_out_id_reg,
      dut.illegal_inst, dut.ecall, dut.ebreak, dut.misalign_load, dut.misalign_store,
      dut.load_fault, dut.store_fault, dut.inst_addr_misaligned);
end
endmodule
