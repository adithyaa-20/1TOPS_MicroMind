// ============================================================
// test_branches.sv — BEQ BNE BLT BGE BLTU BGEU
// Included INSIDE core_sanity_tb module
// ============================================================
task automatic run_test_branches();

    // ── Test 1: BEQ taken ─────────────────────────────────────
    begin : b1
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00500113; // addi x2, x0, 5
        u_imem.mem[idx++] = 32'h00208463; // beq  x1, x2, +8
        u_imem.mem[idx++] = 32'h00000193; // addi x3, x0, 0  (skipped)
        u_imem.mem[idx++] = 32'h00100193; // addi x3, x0, 1  (target)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd1) begin
            $display("  [PASS] BEQ taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BEQ taken: expected=1 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 2: BEQ not-taken ─────────────────────────────────
    begin : b2
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00600113; // addi x2, x0, 6
        u_imem.mem[idx++] = 32'h00208463; // beq  x1, x2, +8 (not taken)
        u_imem.mem[idx++] = 32'h00200193; // addi x3, x0, 2  (fallthrough)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd2) begin
            $display("  [PASS] BEQ not-taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BEQ not-taken: expected=2 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 3: BNE taken ─────────────────────────────────────
    begin : b3
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00600113; // addi x2, x0, 6
        u_imem.mem[idx++] = 32'h00209463; // bne  x1, x2, +8 (taken)
        u_imem.mem[idx++] = 32'h00000193; // addi x3, x0, 0  (skipped)
        u_imem.mem[idx++] = 32'h00300193; // addi x3, x0, 3  (target)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd3) begin
            $display("  [PASS] BNE taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BNE taken: expected=3 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 4: BLT taken (signed) ───────────────────────────
    begin : b4
        int idx = 0;
        u_imem.mem[idx++] = 32'h00300093; // addi x1, x0, 3
        u_imem.mem[idx++] = 32'h00700113; // addi x2, x0, 7
        u_imem.mem[idx++] = 32'h0020C463; // blt  x1, x2, +8 (3<7 taken)
        u_imem.mem[idx++] = 32'h00000193; // skipped
        u_imem.mem[idx++] = 32'h00400193; // addi x3, x0, 4
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd4) begin
            $display("  [PASS] BLT taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BLT taken: expected=4 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 5: BGE taken (signed) ───────────────────────────
    begin : b5
        int idx = 0;
        u_imem.mem[idx++] = 32'h00700093; // addi x1, x0, 7
        u_imem.mem[idx++] = 32'h00300113; // addi x2, x0, 3
        u_imem.mem[idx++] = 32'h0020D463; // bge  x1, x2, +8 (7>=3 taken)
        u_imem.mem[idx++] = 32'h00000193; // skipped
        u_imem.mem[idx++] = 32'h00500193; // addi x3, x0, 5
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd5) begin
            $display("  [PASS] BGE taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BGE taken: expected=5 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 6: BLTU taken (unsigned) ────────────────────────
    begin : b6
        int idx = 0;
        u_imem.mem[idx++] = 32'h00100093; // addi x1, x0, 1
        u_imem.mem[idx++] = 32'hFFF00113; // addi x2, x0, -1 (0xFFFFFFFF)
        u_imem.mem[idx++] = 32'h0020E463; // bltu x1, x2, +8 (1<0xFFFFFFFF)
        u_imem.mem[idx++] = 32'h00000193; // skipped
        u_imem.mem[idx++] = 32'h00600193; // addi x3, x0, 6
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd6) begin
            $display("  [PASS] BLTU taken: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] BLTU taken: expected=6 got=%0d", wb_result);
            total_fail++;
        end
    end

endtask
