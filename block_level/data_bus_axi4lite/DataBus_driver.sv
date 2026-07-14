//=============================================================
// DataBus_driver.sv
// Single active driver covering both halves of the DUT boundary:
//   - CPU/request side: mem_r, mem_wr, funct3, alu_result, rd2
//   - AXI4-Lite subordinate side: arready/rdata/rresp/rvalid,
//     awready/wready/bresp/bvalid, with per-item latency and
//     response-code injection.
// Also drives the async-reset and illegal-state-force control
// items used by the FSM-robustness tests.
//=============================================================

`ifndef DATABUS_DRIVER_SV
`define DATABUS_DRIVER_SV

class DataBus_driver extends uvm_driver #(DataBus_seq_item);

    `uvm_component_utils(DataBus_driver)

    virtual DataBus_if vif;
    semaphore responder_key;

    // Mirrors the DUT's combinational misalignment check exactly
    // (DataBus_AXI4Lite.v: mem_size = funct3[1:0]; misaligned = ...).
    // Computed up front from the item so the responders know
    // definitively whether the DUT will divert to FAULT, instead of
    // racing load_fault/store_fault signal LEVELS -- which can still
    // be sitting HIGH from a PRIOR faulted transaction and falsely
    // trigger an immediate bail-out on a perfectly legal, aligned
    // access that follows it.
    function automatic bit is_misaligned(bit [2:0] funct3, bit [31:0] addr);
        bit [1:0] mem_size;
        mem_size = funct3[1:0];
        return (mem_size[1] && (addr[1:0] != 2'b00)) ||
               (mem_size == 2'b01 && addr[0]);
    endfunction

    function new(string name = "DataBus_driver", uvm_component parent = null);
        super.new(name, parent);
        responder_key = new(1);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual DataBus_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "virtual interface not set for DataBus_driver")
    endfunction

    task run_phase(uvm_phase phase);
        // Idle defaults before the first item / while waiting on reset
        vif.mem_r          <= 1'b0;
        vif.mem_wr         <= 1'b0;
        vif.funct3         <= 3'b000;
        vif.alu_result     <= 32'h0;
        vif.rd2            <= 32'h0;
        vif.axi_arready    <= 1'b0;
        vif.axi_rdata      <= 32'h0;
        vif.axi_rresp      <= 2'b00;
        vif.axi_rvalid     <= 1'b0;
        vif.axi_awready    <= 1'b0;
        vif.axi_wready     <= 1'b0;
        vif.axi_bresp      <= 2'b00;
        vif.axi_bvalid     <= 1'b0;
        vif.force_state_en <= 1'b0;
        vif.force_state_val<= 3'b000;

        // Do not pull/drive any sequence item until the DUT has actually
        // come out of reset -- driving mem_r (or anything else) while
        // rst_n is still low races the DUT's reset logic and can leave
        // its internal FSM wedged the instant reset deasserts.
        @(posedge vif.rst_n);
        @(vif.drv_cb);   // let one clean clock land after reset release

        fork
            begin : debug_probe
                int unsigned cyc;
                cyc = 0;
                forever begin
                    @(vif.drv_cb);
                    cyc++;
                    if (cyc <= 100 || ($time > 1700 && $time < 1850)) begin
                        `uvm_info("DBGPROBE",
                            $sformatf("cyc=%0d rst_n=%0b mem_r=%0b mem_wr=%0b stall_d=%0b axi_awvalid=%0b axi_wvalid=%0b store_fault=%0b dut_state=%0d",
                                      cyc, vif.rst_n, vif.mem_r, vif.mem_wr, vif.drv_cb.stall_d,
                                      vif.drv_cb.axi_awvalid, vif.drv_cb.axi_wvalid,
                                      vif.drv_cb.store_fault, vif.drv_cb.dut_state),
                            UVM_LOW)
                    end
                end
            end
        join_none

        forever begin
            DataBus_seq_item item;
            seq_item_port.get_next_item(item);
            `uvm_info("DRV", $sformatf("driving: %s", item.convert2string()), UVM_HIGH)

            case (item.op_type)
                OP_READ, OP_BOTH: drive_read(item);
                OP_WRITE:         drive_write(item);
                OP_NONE:          drive_idle();
                OP_RAW_TOGGLE:    drive_raw_toggle(item);
                OP_ASYNC_RESET:   drive_async_reset(item);
                OP_FORCE_STATE:   drive_force_state(item);
                default:          drive_idle();
            endcase

            seq_item_port.item_done();
        end
    endtask

    //-----------------------------------------------------
    // Idle: deassert request for one cycle
    //-----------------------------------------------------
    task drive_idle();
        @(vif.drv_cb);
        vif.drv_cb.mem_r  <= 1'b0;
        vif.drv_cb.mem_wr <= 1'b0;
    endtask

    //-----------------------------------------------------
    // Load request: drive mem_r + funct3/addr, service AR/R
    // as the AXI subordinate concurrently, then wait for the
    // DUT to return to IDLE (unless never_ack_ar is set).
    //-----------------------------------------------------
    task drive_read(DataBus_seq_item item);
      do @(vif.drv_cb); while (vif.drv_cb.stall_d);

      vif.drv_cb.mem_r      <= 1'b1;
      vif.drv_cb.mem_wr     <= (item.op_type == OP_BOTH) ? 1'b1 : 1'b0;
      vif.drv_cb.funct3     <= item.funct3;
      vif.drv_cb.alu_result <= item.alu_result;
      vif.drv_cb.rd2        <= item.rd2;

      responder_key.get(1);
      fork

          begin
              axi_read_responder(item);
              responder_key.put(1);
          end
      join_none   // waits for BOTH: mem_r cleared after 1 cycle (original timing)
           // AND the responder to fully finish (fixes the earlier leak)

      @(vif.drv_cb);
      vif.drv_cb.mem_r  <= 1'b0;
      vif.drv_cb.mem_wr <= 1'b0;

      if (!item.never_ack_ar) begin
        do @(vif.drv_cb); while (vif.drv_cb.stall_d);
      end
    endtask

    //-----------------------------------------------------
    // Store request: drive mem_wr + addr/data, service AW/W/B
    // concurrently, then wait for completion (unless
    // never_ack_w is set).
    //-----------------------------------------------------
    task drive_write(DataBus_seq_item item);
      do @(vif.drv_cb); while (vif.drv_cb.stall_d);

      vif.drv_cb.mem_r      <= 1'b0;
      vif.drv_cb.mem_wr     <= 1'b1;
      vif.drv_cb.funct3     <= item.funct3;
      vif.drv_cb.alu_result <= item.alu_result;
      vif.drv_cb.rd2        <= item.rd2;

      responder_key.get(1);
      fork

        begin
            axi_write_responder(item);
            responder_key.put(1);
        end
      join_none

      @(vif.drv_cb);
      vif.drv_cb.mem_r  <= 1'b0;
      vif.drv_cb.mem_wr <= 1'b0;

      if (!item.never_ack_w) begin
         do @(vif.drv_cb); while (vif.drv_cb.stall_d);
      end
    endtask

    //-----------------------------------------------------
    // AXI subordinate — read address + read data channels
    //-----------------------------------------------------
    task axi_read_responder(DataBus_seq_item item);
      int unsigned n;
      `uvm_info("DRVDBG", $sformatf("axi_read_responder: enter @ %0t", $time), UVM_LOW)

      if (is_misaligned(item.funct3, item.alu_result)) begin
          `uvm_info("DRVDBG", $sformatf("axi_read_responder: misaligned (predicted), no AXI txn @ %0t", $time), UVM_LOW)
          return;
      end

      if (item.ar_ready_early && !item.never_ack_ar) begin
          // Assert arready speculatively, BEFORE the master raises arvalid,
          // to exercise the (arvalid==0, arready==1) cond bin.
          vif.drv_cb.axi_arready <= 1'b1;
          do @(vif.drv_cb); while (!vif.drv_cb.axi_arvalid);
          `uvm_info("DRVDBG", $sformatf("axi_read_responder: saw arvalid (ready was early) @ %0t", $time), UVM_LOW)
          @(vif.drv_cb);
          vif.drv_cb.axi_arready <= 1'b0;
          `uvm_info("DRVDBG", $sformatf("axi_read_responder: AR handshake done (early) @ %0t", $time), UVM_LOW)
      end else begin
          do @(vif.drv_cb); while (!vif.drv_cb.axi_arvalid);
          `uvm_info("DRVDBG", $sformatf("axi_read_responder: saw arvalid @ %0t", $time), UVM_LOW)

          if (item.never_ack_ar) begin
             vif.drv_cb.axi_arready <= 1'b0;
             return;
          end

          n = item.ar_latency;
          repeat (n) @(vif.drv_cb);

          vif.drv_cb.axi_arready <= 1'b1;
          @(vif.drv_cb);
          vif.drv_cb.axi_arready <= 1'b0;
          `uvm_info("DRVDBG", $sformatf("axi_read_responder: AR handshake done @ %0t", $time), UVM_LOW)
      end

      n = item.r_latency;
      `uvm_info("DRVDBG", $sformatf("axi_read_responder: r_latency=%0d @ %0t", n, $time), UVM_LOW)
      repeat (n) @(vif.drv_cb);

      vif.drv_cb.axi_rdata  <= item.axi_rdata;
      vif.drv_cb.axi_rresp  <= item.axi_rresp;
      vif.drv_cb.axi_rvalid <= 1'b1;
      `uvm_info("DRVDBG", $sformatf("axi_read_responder: asserted rvalid @ %0t", $time), UVM_LOW)
       @(vif.drv_cb);
        while (!vif.drv_cb.axi_rready) @(vif.drv_cb);
      vif.drv_cb.axi_rvalid <= 1'b0;
      `uvm_info("DRVDBG", $sformatf("axi_read_responder: R handshake done, exit @ %0t", $time), UVM_LOW)
    endtask

    //-----------------------------------------------------
    // AXI subordinate — write address + write data + write
    // response channels. AW and W are serviced independently
    // (their own latencies decide which completes first), then
    // B is issued once both have completed. A third branch races
    // against store_fault: a misaligned-store access is diverted
    // by the DUT to a fault response WITHOUT ever driving the AXI
    // bus, so if store_fault wins the race, the responder bails
    // out immediately instead of waiting forever for an AW/W
    // handshake that will never come (TC_DIR_13).
    //-----------------------------------------------------
    task axi_write_responder(DataBus_seq_item item);
        bit aw_done, w_done;
        `uvm_info("DRVDBG", $sformatf("axi_write_responder: enter @ %0t", $time), UVM_LOW)
        aw_done = 1'b0;
        w_done  = 1'b0;

        if (is_misaligned(item.funct3, item.alu_result)) begin
            `uvm_info("DRVDBG", $sformatf("axi_write_responder: misaligned (predicted), no AXI txn @ %0t", $time), UVM_LOW)
            return;
        end

        fork
            begin : aw_branch
                int unsigned n;
                if (item.aw_ready_early) begin
                    // Assert awready speculatively, BEFORE awvalid rises,
                    // to exercise the (awvalid==0, awready==1) cond bin.
                    vif.drv_cb.axi_awready <= 1'b1;
                    while (!vif.drv_cb.axi_awvalid) @(vif.drv_cb);
                    @(vif.drv_cb);
                    vif.drv_cb.axi_awready <= 1'b0;
                    aw_done = 1'b1;
                end else begin
                    while (!vif.drv_cb.axi_awvalid) @(vif.drv_cb);
                    n = item.aw_latency;
                    repeat (n) @(vif.drv_cb);
                    vif.drv_cb.axi_awready <= 1'b1;
                    @(vif.drv_cb);
                    vif.drv_cb.axi_awready <= 1'b0;
                    aw_done = 1'b1;
                end
            end
            begin : w_branch
                int unsigned n;
                if (item.never_ack_w) begin
                    while (!vif.drv_cb.axi_wvalid) @(vif.drv_cb);
                    vif.drv_cb.axi_wready <= 1'b0;
                end
                else if (item.w_ready_early) begin
                    // Assert wready speculatively, BEFORE wvalid rises,
                    // to exercise the (wvalid==0, wready==1) cond bin.
                    vif.drv_cb.axi_wready <= 1'b1;
                    while (!vif.drv_cb.axi_wvalid) @(vif.drv_cb);
                    @(vif.drv_cb);
                    vif.drv_cb.axi_wready <= 1'b0;
                    w_done = 1'b1;
                end
                else begin
                    while (!vif.drv_cb.axi_wvalid) @(vif.drv_cb);
                    n = item.w_latency;
                    repeat (n) @(vif.drv_cb);
                    vif.drv_cb.axi_wready <= 1'b1;
                    @(vif.drv_cb);
                    vif.drv_cb.axi_wready <= 1'b0;
                    w_done = 1'b1;
                end
            end
        join

        if (item.never_ack_w) return; // TC_ILL_05: AW completes, W never does

        wait (aw_done && w_done);

        repeat (item.b_latency) @(vif.drv_cb);
        vif.drv_cb.axi_bresp  <= item.axi_bresp;
        vif.drv_cb.axi_bvalid <= 1'b1;
        @(vif.drv_cb);
        while (!vif.drv_cb.axi_bready) @(vif.drv_cb);
        vif.drv_cb.axi_bvalid <= 1'b0;
    endtask

    //-----------------------------------------------------
    // Raw unconstrained toggle: slam every controllable signal
    // for exactly one cycle, no protocol/handshake awareness.
    // Used for TC_RAND_02 (glitch/X-free stress).
    //-----------------------------------------------------
    task drive_raw_toggle(DataBus_seq_item item);
        @(vif.drv_cb);
        vif.drv_cb.mem_r       <= item.mem_r;
        vif.drv_cb.mem_wr      <= item.mem_wr;
        vif.drv_cb.funct3      <= item.funct3;
        vif.drv_cb.alu_result  <= item.alu_result;
        vif.drv_cb.rd2         <= item.rd2;
        vif.drv_cb.axi_arready <= item.never_ack_ar ? 1'b0 : item.ar_latency[0];
        vif.drv_cb.axi_rdata   <= item.axi_rdata;
        vif.drv_cb.axi_rresp   <= item.axi_rresp;
        vif.drv_cb.axi_rvalid  <= item.r_latency[0];
        vif.drv_cb.axi_awready <= item.aw_latency[0];
        vif.drv_cb.axi_wready  <= item.never_ack_w ? 1'b0 : item.w_latency[0];
        vif.drv_cb.axi_bresp   <= item.axi_bresp;
        vif.drv_cb.axi_bvalid  <= item.b_latency[0];

    endtask

    //-----------------------------------------------------
    // Asynchronous reset pulse mid-transaction (TC_DIR_16)
    // Deliberately not aligned to the clocking-block edge so
    // the assertion is genuinely asynchronous, not just a
    // synchronous reset applied on a clock boundary.
    //-----------------------------------------------------
    task drive_async_reset(DataBus_seq_item item);
    // Clear every signal this driver owns -- CPU-side request signals
    // AND AXI-subordinate-side response signals -- through the clocking
    // block, so nothing left stuck by a preceding protocol-unaware item
    // (e.g. OP_RAW_TOGGLE) can trigger a phantom handshake or desync a
    // forked responder task the instant reset deasserts.
       vif.drv_cb.mem_r       <= 1'b0;
       vif.drv_cb.mem_wr      <= 1'b0;
       vif.drv_cb.axi_arready <= 1'b0;
       vif.drv_cb.axi_rvalid  <= 1'b0;
       vif.drv_cb.axi_awready <= 1'b0;
       vif.drv_cb.axi_wready  <= 1'b0;
       vif.drv_cb.axi_bvalid  <= 1'b0;
       @(vif.drv_cb);

       #1; // offset from the clock edge
       vif.rst_n = 1'b0;
       repeat (item.reset_assert_cycles) @(posedge vif.clk);
       #1;
       vif.rst_n = 1'b1;
    endtask

    //-----------------------------------------------------
    // Force the internal FSM state to an illegal encoding
    // (3'd6 / 3'd7) for N cycles, then release (TC_DIR_17 /
    // TC_ILL_03). Actual force/release is applied in tb_top,
    // triggered off force_state_en edges.
    //-----------------------------------------------------
    task drive_force_state(DataBus_seq_item item);
        @(vif.drv_cb);
        vif.force_state_val <= item.force_state_value;
        vif.force_state_en  <= 1'b1;
        repeat (item.force_state_cycles) @(vif.drv_cb);
        vif.force_state_en  <= 1'b0;
        @(vif.drv_cb); // allow the DUT one clock to recover
    endtask

endclass

`endif // DATABUS_DRIVER_SV
