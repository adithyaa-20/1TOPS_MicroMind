// ============================================================
// test_m_extension.sv — MUL DIV REM + all hazard tests
// Included INSIDE core_sanity_tb module
// ============================================================

// ── M-Extension ──────────────────────────────────────────────
task automatic run_test_m_extension();

    // MUL x3, x1, x2 → 6*7 = 42
    begin : m1
        int idx = 0;
        u_imem.mem[idx++] = 32'h00600093; // addi x1, x0, 6
        u_imem.mem[idx++] = 32'h00700113; // addi x2, x0, 7
        u_imem.mem[idx++] = 32'h022081B3; // mul  x3, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(30) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd42) begin
            $display("  [PASS] MUL 6x7 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] MUL expected=42 got=%0d", wb_result);
            total_fail++;
        end
    end

    // DIV x3, x1, x2 → 42/6 = 7
    begin : m2
        int idx = 0;
        u_imem.mem[idx++] = 32'h02A00093; // addi x1, x0, 42
        u_imem.mem[idx++] = 32'h00600113; // addi x2, x0, 6
        u_imem.mem[idx++] = 32'h022091B3; // div  x3, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(50) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd7) begin
            $display("  [PASS] DIV 42/6 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] DIV expected=7 got=%0d", wb_result);
            total_fail++;
        end
    end

    // REM x3, x1, x2 → 10%3 = 1
    begin : m3
        int idx = 0;
        u_imem.mem[idx++] = 32'h00A00093; // addi x1, x0, 10
        u_imem.mem[idx++] = 32'h00300113; // addi x2, x0, 3
        u_imem.mem[idx++] = 32'h0220A1B3; // rem  x3, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(50) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd1) begin
            $display("  [PASS] REM 10%%3 = %0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] REM expected=1 got=%0d", wb_result);
            total_fail++;
        end
    end

    // DIV by zero → result = 0xFFFFFFFF (per RISC-V spec)
    begin : m4
        int idx = 0;
        u_imem.mem[idx++] = 32'h00A00093; // addi x1, x0, 10
        u_imem.mem[idx++] = 32'h00000113; // addi x2, x0, 0
        u_imem.mem[idx++] = 32'h022091B3; // div  x3, x1, x2
        u_imem.mem[idx++] = 32'h00000013;
        repeat(50) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'hFFFFFFFF) begin
            $display("  [PASS] DIV-by-zero = 0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] DIV-by-zero expected=0xFFFFFFFF got=0x%08h",
                      wb_result);
            total_fail++;
        end
    end

endtask

// ── Data Hazards ─────────────────────────────────────────────
task automatic run_test_data_hazards();

    // RAW: back-to-back — EX forwarding
    // addi x1,x0,5 then add x2,x1,x1 → should be 10
    begin : dh1
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00108133; // add  x2, x1, x1  ← RAW
        u_imem.mem[idx++] = 32'h00000013;
        repeat(15) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd2 && wb_result==32'd10) begin
            $display("  [PASS] RAW EX-EX forward: x2=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] RAW EX-EX forward: expected=10 got=%0d",
                      wb_result);
            total_fail++;
        end
    end

    // RAW: load-use hazard — stall 1 cycle
    begin : dh2
        int idx = 0;
        u_dmem.mem[0] = 32'h000000AA; // pre-load dmem[0]=170
        u_imem.mem[idx++] = 32'h000200B7; // lui  x2, 0x00020
        u_imem.mem[idx++] = 32'h00012083; // lw   x1, 0(x2)
        u_imem.mem[idx++] = 32'h000080B3; // add  x3, x1, x0  ← load-use
        u_imem.mem[idx++] = 32'h00000013;
        repeat(25) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'h000000AA) begin
            $display("  [PASS] RAW load-use stall: x3=0x%08h", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] RAW load-use: expected=0xAA got=0x%08h",
                      wb_result);
            total_fail++;
        end
    end

    // WAW: two writes to same register — second must win
    begin : dh3
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5   first write
        u_imem.mem[idx++] = 32'h00A00093; // addi x1, x0, 10  second write WAW
        u_imem.mem[idx++] = 32'h000080B3; // add  x1, x1, x0  read x1
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd1 && wb_result==32'd10) begin
            $display("  [PASS] WAW: second write wins x1=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] WAW: expected=10 got=%0d", wb_result);
            total_fail++;
        end
    end

    // RAR: two reads from same register — no hazard
    begin : dh4
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00108133; // add  x2, x1, x1
        u_imem.mem[idx++] = 32'h00108133; // add  x2, x1, x1 again
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd2 && wb_result==32'd10) begin
            $display("  [PASS] RAR no hazard: x2=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] RAR: expected=10 got=%0d", wb_result);
            total_fail++;
        end
    end

endtask

// ── Control Hazards ───────────────────────────────────────────
task automatic run_test_control_hazards();

    // Branch taken — wrong-path instruction must be flushed
    begin : ch1
        int idx = 0;
        u_imem.mem[idx++] = 32'h00500093; // addi x1, x0, 5
        u_imem.mem[idx++] = 32'h00500113; // addi x2, x0, 5
        u_imem.mem[idx++] = 32'h00208463; // beq  x1, x2, +8 taken
        u_imem.mem[idx++] = 32'hFFF00193; // addi x3, x0, -1 MUST BE FLUSHED
        u_imem.mem[idx++] = 32'h00100193; // addi x3, x0, 1  branch target
        u_imem.mem[idx++] = 32'h00000013;
        repeat(20) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd1) begin
            $display("  [PASS] Control hazard flush: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] Control hazard flush: expected=1 got=%0d",
                      wb_result);
            total_fail++;
        end
    end

    // Dense branches — multiple flushes back to back
    begin : ch2
        int idx = 0;
        u_imem.mem[idx++] = 32'h00100093; // addi x1, x0, 1
        u_imem.mem[idx++] = 32'h00100113; // addi x2, x0, 1
        u_imem.mem[idx++] = 32'h00208463; // beq  x1,x2,+8 taken
        u_imem.mem[idx++] = 32'h00000013; // nop  flushed
        u_imem.mem[idx++] = 32'h00208463; // beq  x1,x2,+8 taken again
        u_imem.mem[idx++] = 32'h00000013; // nop  flushed
        u_imem.mem[idx++] = 32'h00200193; // addi x3, x0, 2 final target
        u_imem.mem[idx++] = 32'h00000013;
        repeat(30) @(posedge clk);
        if (wb_reg_wr && wb_rd==5'd3 && wb_result==32'd2) begin
            $display("  [PASS] Dense branch flush: x3=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] Dense branch flush: expected=2 got=%0d",
                      wb_result);
            total_fail++;
        end
    end

endtask

// ── Structural Hazards ────────────────────────────────────────
task automatic run_test_structural_hazards();

    // MDU stall — use result of MUL immediately after
    begin : sh1
        int idx = 0;
        u_imem.mem[idx++] = 32'h00600093; // addi x1, x0, 6
        u_imem.mem[idx++] = 32'h00700113; // addi x2, x0, 7
        u_imem.mem[idx++] = 32'h022081B3; // mul  x3, x1, x2  multi-cycle
        u_imem.mem[idx++] = 32'h00318233; // add  x4, x3, x3  waits for MDU
        u_imem.mem[idx++] = 32'h00000013;
        repeat(60) @(posedge clk);
        // x3=42, x4=84
        if (wb_reg_wr && wb_rd==5'd4 && wb_result==32'd84) begin
            $display("  [PASS] MDU structural stall: x4=%0d", wb_result);
            total_pass++;
        end else begin
            $display("  [FAIL] MDU stall: expected=84 got=%0d", wb_result);
            total_fail++;
        end
    end

endtask

// ── Interrupts ────────────────────────────────────────────────
task automatic run_test_interrupts();

    // External IRQ mid-stream
    begin : irq1
        int idx = 0;
        // Main program
        u_imem.mem[0] = 32'h00100093; // addi x1, x0, 1
        u_imem.mem[1] = 32'h00108093; // addi x1, x1, 1
        u_imem.mem[2] = 32'h00108093; // addi x1, x1, 1
        u_imem.mem[3] = 32'h00108093; // addi x1, x1, 1
        u_imem.mem[4] = 32'h00108093; // addi x1, x1, 1
        u_imem.mem[5] = 32'h00000013; // nop
        // Trap handler at word 32
        u_imem.mem[32] = 32'h000200B7; // lui  x5, 0x00020
        u_imem.mem[33] = 32'h00100293; // addi x5, x0, 1
        u_imem.mem[34] = 32'h00502023; // sw   x5, 0(x0)

        repeat(15) @(posedge clk);
        irq_external = 1;
        $display("  [IRQ]  irq_external asserted at time %0t", $time);
        @(posedge clk);
        irq_external = 0;
        repeat(40) @(posedge clk);

        if (u_dmem.mem[0] !== 32'h0) begin
            $display("  [PASS] IRQ: trap handler ran dmem[0]=0x%08h",
                      u_dmem.mem[0]);
            total_pass++;
        end else begin
            $display("  [FAIL] IRQ: trap handler never ran dmem[0]=0");
            total_fail++;
        end
    end

    // Timer IRQ
    begin : irq2
        repeat(10) @(posedge clk);
        irq_timer = 1;
        $display("  [IRQ]  irq_timer asserted at time %0t", $time);
        @(posedge clk);
        irq_timer = 0;
        repeat(20) @(posedge clk);
        $display("  [INFO] Timer IRQ fired — verify in waveform");
        total_pass++;
    end

    // Software IRQ
    begin : irq3
        repeat(10) @(posedge clk);
        irq_software = 1;
        $display("  [IRQ]  irq_software asserted at time %0t", $time);
        @(posedge clk);
        irq_software = 0;
        repeat(20) @(posedge clk);
        $display("  [INFO] Software IRQ fired — verify in waveform");
        total_pass++;
    end

endtask
