// ============================================================
// test_load_store.sv — SW LW SB LB LBU SH LH LHU
// Included INSIDE core_sanity_tb module
// ============================================================
task automatic run_test_load_store();

    // ── Test 1: SW then LW ───────────────────────────────────
    begin : ls1
        int idx = 0;
        u_imem.mem[idx++] = 32'h000200B7; // lui  x1, 0x00020 (dmem base)
        u_imem.mem[idx++] = 32'hDEA00113; // addi x2, x0, 0xDEA
        u_imem.mem[idx++] = 32'h0020A023; // sw   x2, 0(x1)
        u_imem.mem[idx++] = 32'h0000A183; // lw   x3, 0(x1)
        u_imem.mem[idx++] = 32'h00000013;
        repeat(25) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'h00000DEA) begin
            $display("  [PASS] SW/LW: 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SW/LW: expected=0xDEA got=0x%08h", wb_result);
            total_fail++;
        end
    end

    // ── Test 2: SH then LH (sign extension) ──────────────────
    begin : ls2
        int idx = 0;
        u_imem.mem[idx++] = 32'h000200B7; // lui  x1, 0x00020
        u_imem.mem[idx++] = 32'hFFF00113; // addi x2, x0, -1
        u_imem.mem[idx++] = 32'h00209023; // sh   x2, 0(x1)
        u_imem.mem[idx++] = 32'h00009183; // lh   x3, 0(x1) → sign ext 0xFFFFFFFF
        u_imem.mem[idx++] = 32'h00000013;
        repeat(25) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'hFFFFFFFF) begin
            $display("  [PASS] SH/LH sign-ext: 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SH/LH sign-ext: expected=0xFFFFFFFF got=0x%08h",
                      wb_result);
            total_fail++;
        end
    end

    // ── Test 3: LHU (zero extension) ─────────────────────────
    begin : ls3
        int idx = 0;
        u_imem.mem[idx++] = 32'h000200B7; // lui  x1, 0x00020
        u_imem.mem[idx++] = 32'hFFF00113; // addi x2, x0, -1
        u_imem.mem[idx++] = 32'h00209023; // sh   x2, 0(x1)
        u_imem.mem[idx++] = 32'h0000D183; // lhu  x3, 0(x1) → 0x0000FFFF
        u_imem.mem[idx++] = 32'h00000013;
        repeat(25) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'h0000FFFF) begin
            $display("  [PASS] LHU zero-ext: 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] LHU zero-ext: expected=0x0000FFFF got=0x%08h",
                      wb_result);
            total_fail++;
        end
    end

    // ── Test 4: SB then LBU ──────────────────────────────────
    begin : ls4
        int idx = 0;
        u_imem.mem[idx++] = 32'h000200B7; // lui  x1, 0x00020
        u_imem.mem[idx++] = 32'h0AB00113; // addi x2, x0, 0xAB
        u_imem.mem[idx++] = 32'h00208023; // sb   x2, 0(x1)
        u_imem.mem[idx++] = 32'h0000C183; // lbu  x3, 0(x1) → 0x000000AB
        u_imem.mem[idx++] = 32'h00000013;
        repeat(25) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'h000000AB) begin
            $display("  [PASS] SB/LBU: 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] SB/LBU: expected=0xAB got=0x%08h", wb_result);
            total_fail++;
        end
    end

endtask
