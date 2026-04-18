// ============================================================
// test_jumps.sv — JAL JALR
// Included INSIDE core_sanity_tb module
// ============================================================
task automatic run_test_jumps();

    // ── Test 1: JAL x1, +8 ───────────────────────────────────
    begin : j1
        int idx = 0;
        u_imem.mem[idx++] = 32'h008000EF; // jal  x1, +8
        u_imem.mem[idx++] = 32'h00000013; // nop  (skipped)
        u_imem.mem[idx++] = 32'h00100113; // addi x2, x0, 1  (target)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd2 && wb_result==32'd1) begin
            $display("  [PASS] JAL: jumped correctly x2=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] JAL: expected x2=1 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 2: JALR x3, x1, 0 ───────────────────────────────
    begin : j2
        int idx = 0;
        u_imem.mem[idx++] = 32'h00C00093; // addi x1, x0, 12
        u_imem.mem[idx++] = 32'h000080E7; // jalr x1, x1, 0
        u_imem.mem[idx++] = 32'h00000013; // nop  (skipped)
        u_imem.mem[idx++] = 32'h00200193; // addi x3, x0, 2  (target)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd2) begin
            $display("  [PASS] JALR: jumped correctly x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] JALR: expected x3=2 got=%0d", wb_result);
            total_fail++;
        end
    end

endtask
