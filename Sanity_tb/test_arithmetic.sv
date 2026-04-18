// ============================================================
// test_arithmetic.sv
// Included INSIDE core_sanity_tb module
// Directly accesses: clk, u_imem.mem, u_dmem.mem,
//                    wb_reg_wr, wb_rd, wb_result,
//                    total_pass, total_fail
// ============================================================
task automatic run_test_arithmetic();

    // ── Test 1: ADDI x1, x0, 5 → x1 = 5 ─────────────────────
    begin : t1
        logic [31:0] got; logic timed_out;
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00000013; // nop
        repeat(10) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd1 && wb_result==32'd5) begin
            $display("  [PASS] ADDI x1,x0,5 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] ADDI x1,x0,5 expected=5 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 2: ADD x3, x1, x2 → 5+4 = 9 ───────────────────
    begin : t2
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00400113; // addi x2, x0, 4
        u_imem.mem[idx++] = 32'h002081B3; // add  x3, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd9) begin
            $display("  [PASS] ADD x3,x1,x2 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] ADD x3,x1,x2 expected=9 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 3: SUB x4, x3, x1 → 9-5 = 4 ───────────────────
    begin : t3
        int idx = 0;
        u_imem.mem[idx++] = 32'h00900193; // addi x3, x0, 9
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h40118233; // sub  x4, x3, x1
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd4 && wb_result==32'd4) begin
            $display("  [PASS] SUB x4,x3,x1 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SUB x4,x3,x1 expected=4 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 4: AND x5, x1, x2 → 5&3 = 1 ───────────────────
    begin : t4
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00300113; // addi x2, x0, 3
        u_imem.mem[idx++] = 32'h0020F2B3; // and  x5, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd5 && wb_result==32'd1) begin
            $display("  [PASS] AND x5,x1,x2 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] AND x5,x1,x2 expected=1 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 5: OR x6, x1, x2 → 5|3 = 7 ────────────────────
    begin : t5
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00300113; // addi x2, x0, 3
        u_imem.mem[idx++] = 32'h00206333; // or   x6, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd6 && wb_result==32'd7) begin
            $display("  [PASS] OR x6,x1,x2 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] OR x6,x1,x2 expected=7 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 6: XOR x7, x1, x2 → 5^3 = 6 ───────────────────
    begin : t6
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00300113; // addi x2, x0, 3
        u_imem.mem[idx++] = 32'h002043B3; // xor  x7, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd7 && wb_result==32'd6) begin
            $display("  [PASS] XOR x7,x1,x2 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] XOR x7,x1,x2 expected=6 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 7: SLL x8, x1, x2 → 1<<2 = 4 ──────────────────
    begin : t7
        int idx = 0;
        u_imem.mem[idx++] = 32'h00100093; // addi x1, x0, 1
        u_imem.mem[idx++] = 32'h00200113; // addi x2, x0, 2
        u_imem.mem[idx++] = 32'h00209433; // sll  x8, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd8 && wb_result==32'd4) begin
            $display("  [PASS] SLL x8,x1,x2 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SLL x8,x1,x2 expected=4 got=%0d", wb_result);
            total_fail++;
        end
    end

    // ── Test 8: LUI x10, 0x12345 → 0x12345000 ───────────────
    begin : t8
        int idx = 0;
        u_imem.mem[idx++] = 32'h12345537; // lui x10, 0x12345
        u_imem.mem[idx++] = 32'h00000013;
        repeat(10) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd10 && wb_result==32'h12345000) begin
            $display("  [PASS] LUI x10 = 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] LUI expected=0x12345000 got=0x%08h", wb_result);
            total_fail++;
        end
    end

    // ── Test 9: SLTI x11, x1, 10 → x1=5 < 10 → x11=1 ───────
    begin : t9
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00A0A593; // slti x11, x1, 10
        u_imem.mem[idx++] = 32'h00000013;
        repeat(12) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd11 && wb_result==32'd1) begin
            $display("  [PASS] SLTI x11,x1,10 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SLTI expected=1 got=%0d", wb_result);
            total_fail++;
        end
    end

endtask
