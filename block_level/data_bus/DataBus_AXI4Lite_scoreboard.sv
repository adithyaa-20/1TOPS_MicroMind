`ifndef DATABUS_AXI4LITE_SCOREBOARD_SV
`define DATABUS_AXI4LITE_SCOREBOARD_SV

`uvm_analysis_imp_decl(_sb_req)
`uvm_analysis_imp_decl(_sb_axi)

//=================================================================
// databus_scoreboard : mirrors the DUT's combinational decode
// (mem_size, misalignment, WSTRB/write-data generation, load
// extraction) to predict expected results, and cross-checks
// against what req_monitor / axi_monitor actually observed.
//
// req_mon_item is now written twice by req_monitor:
//   - is_complete=0 at issue time  -> pushed into pending_req_q
//     immediately, so pairing can never race against axi_monitor's
//     completion-triggered pop.
//   - is_complete=1 at completion time -> the SAME item object is
//     updated in place with load_data/load_fault/store_fault; only
//     misaligned (never-pushed) requests are checked here, since
//     aligned requests are checked in write_sb_axi once popped.
//
// NOTE: misaligned accesses never generate an AXI transaction on
// this DUT -- they are blocked/faulted before reaching the bus.
// pending_req_q must therefore only ever hold ALIGNED requests;
// pushing a misaligned entry leaves it permanently stuck at the
// front of the queue (no AXI event will ever pop it), which then
// pairs every subsequent real AXI transaction against the wrong
// (stale) request -- cascading araddr/awaddr mismatches and
// eventually stalling the last transaction into a watchdog
// timeout. Confirmed empirically: logged AXI transaction addresses
// consistently belong to the request AFTER the misaligned one(s),
// never the misaligned request itself.
//=================================================================
class databus_scoreboard extends uvm_component;

    `uvm_component_utils(databus_scoreboard)

    uvm_analysis_imp_sb_req #(req_mon_item, databus_scoreboard) req_export;
    uvm_analysis_imp_sb_axi #(axi_mon_item, databus_scoreboard) axi_export;

    req_mon_item pending_req_q[$];

    int unsigned match_count;
    int unsigned mismatch_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        req_export = new("req_export", this);
        axi_export = new("axi_export", this);
    endfunction

    //-------------------------------------------------------------
    // req_monitor side : push at issue time, fault-check at
    // completion time (misaligned requests only)
    //-------------------------------------------------------------
    function void write_sb_req(req_mon_item t);
        bit exp_misaligned;

        exp_misaligned = compute_misaligned(t.funct3, t.alu_result);

        if (!t.is_complete) begin
                // issue-time call: push ALL mem_r/mem_wr requests, aligned or
                // misaligned. The DUT still drives a real AXI transaction for
                // misaligned accesses (it just raises load_fault/store_fault
                // alongside it), so axi_monitor will still see an event and call
                // write_sb_axi, which pops unconditionally. If misaligned requests
                // were excluded here, that pop would desync against the wrong
                // (next) request and cascade mismatches from then on.
                if ((t.mem_r || t.mem_wr) && !exp_misaligned) begin
                        pending_req_q.push_back(t);
                        `uvm_info("SB_DEBUG", $sformatf(
                            "PUSH addr=%0h funct3=%0b mem_r=%0b mem_wr=%0b qsize=%0d",
                            t.alu_result, t.funct3, t.mem_r, t.mem_wr,pending_req_q.size()), UVM_LOW)
                end
        end
        else begin
            // completion-time call: only misaligned requests need a
            // check here (the fault flags aren't verified in write_sb_axi
            // since data/strobe checks are skipped for misaligned entries
            // there). Aligned requests are checked entirely in write_sb_axi
            // once popped, since the same object handle in the queue is
            // mutated in place by the monitor.
            if (t.mem_r && exp_misaligned) begin
                check_result(t.misalign_load === 1'b1 && t.load_fault === 1'b0, $sformatf(
                    "misaligned load (funct3=%0b addr=%0h): misalign_load=%0b load_fault=%0b, expected 1/0",
                    t.funct3, t.alu_result, t.misalign_load, t.load_fault));
            end
            else if (t.mem_wr && exp_misaligned) begin
                check_result(t.misalign_store === 1'b1 && t.store_fault === 1'b0, $sformatf(
                    "misaligned store (funct3=%0b addr=%0h): misalign_store=%0b store_fault=%0b, expected 1/0",
                    t.funct3, t.alu_result, t.misalign_store, t.store_fault));
            end
        end
    endfunction

    //-------------------------------------------------------------
    // axi_monitor side : address/data/wstrb generation + load
    // extraction, paired in-order with the pending request queue
    //-------------------------------------------------------------
    function void write_sb_axi(axi_mon_item t);
        req_mon_item req;
        bit [3:0]  exp_wstrb;
        bit [31:0] exp_wdata;
        bit [31:0] exp_load_data;
        bit        req_misaligned;

        if (!pending_req_q.size()) begin
            `uvm_warning("SB", "AXI transaction observed with no pending request; ignoring")
            return;
        end
        req = pending_req_q.pop_front();
        `uvm_info("DBG_RACE", $sformatf("SB_POP  time=%0t item_id=%0d load_data=%0h", $time, req.get_inst_id(), req.load_data), UVM_LOW)

        `uvm_info("SB_DEBUG", $sformatf(
            "POP addr=%0h r_txn=%0b w_txn=%0b qsize_after=%0d",
            req.alu_result, t.r_txn_valid, t.w_txn_valid, pending_req_q.size()), UVM_LOW)

        // Only aligned requests are ever pushed (see write_sb_req), so
        // every entry popped here is guaranteed aligned -- no misaligned
        // branch needed.
        if (t.r_txn_valid) begin
            check_result(t.araddr === req.alu_result, $sformatf(
                "araddr mismatch: exp=%0h got=%0h", req.alu_result, t.araddr));

            if (t.rresp == AXI_OKAY_C) begin
                check_result(req.load_fault === 1'b0, "load_fault should be 0 on RRESP=OKAY");
                exp_load_data = compute_load_data(req.funct3, req.alu_result, t.rdata);
                check_result(req.load_data === exp_load_data, $sformatf(
                    "load_data mismatch: exp=%0h got=%0h (rdata=%0h funct3=%0b addr=%0h)",
                    exp_load_data, req.load_data, t.rdata, req.funct3, req.alu_result));
            end
            else begin
                check_result(req.load_fault === 1'b1, "load_fault should be 1 on RRESP error");
                check_result(req.load_data === 32'h0, "load_data should be 0 on RRESP error");
            end
        end

        if (t.w_txn_valid) begin
            check_result(t.awaddr === req.alu_result, $sformatf(
                "awaddr mismatch: exp=%0h got=%0h", req.alu_result, t.awaddr));

            exp_wstrb = compute_wstrb(req.funct3, req.alu_result);
            exp_wdata = compute_wdata(req.funct3, req.alu_result, req.rd2);

            check_result(t.wstrb === exp_wstrb, $sformatf(
                "wstrb mismatch: exp=%0b got=%0b", exp_wstrb, t.wstrb));
            check_result(t.wdata === exp_wdata, $sformatf(
                "wdata mismatch: exp=%0h got=%0h", exp_wdata, t.wdata));

            if (t.bresp == AXI_OKAY_C)
                check_result(t.store_fault_bus === 1'b0, "store_fault should be 0 on BRESP=OKAY");
            else
                check_result(t.store_fault_bus === 1'b1, "store_fault should be 1 on BRESP error");
        end
    endfunction

    //-------------------------------------------------------------
    // Reference model helpers (mirror the DUT's combinational logic)
    //-------------------------------------------------------------
    function automatic bit compute_misaligned(bit [2:0] funct3, bit [31:0] addr);
        bit [1:0] mem_size = funct3[1:0];
        return (mem_size[1] && (addr[1:0] != 2'b00)) || (mem_size == 2'b01 && addr[0]);
    endfunction

    function automatic bit [3:0] compute_wstrb(bit [2:0] funct3, bit [31:0] addr);
        bit [1:0] mem_size = funct3[1:0];
        case (mem_size)
            2'b00: case (addr[1:0])
                       2'b00: return 4'b0001;
                       2'b01: return 4'b0010;
                       2'b10: return 4'b0100;
                       default: return 4'b1000;
                   endcase
            2'b01: return addr[1] ? 4'b1100 : 4'b0011;
            default: return 4'b1111;
        endcase
    endfunction

    function automatic bit [31:0] compute_wdata(bit [2:0] funct3, bit [31:0] addr, bit [31:0] rd2);
        bit [1:0] mem_size = funct3[1:0];
        case (mem_size)
            2'b00:   return {4{rd2[7:0]}};
            2'b01:   return {2{rd2[15:0]}};
            default: return rd2;
        endcase
    endfunction

    function automatic bit [31:0] compute_load_data(bit [2:0] funct3, bit [31:0] addr, bit [31:0] rdata);
        bit [1:0]  byte_addr = addr[1:0];
        bit [7:0]  byte_sel  = rdata[(byte_addr * 8) +: 8];
        bit [15:0] half_sel  = rdata[(byte_addr[1] * 16) +: 16];
        case (funct3)
            3'b000:  return {{24{byte_sel[7]}},  byte_sel};   // LB
            3'b001:  return {{16{half_sel[15]}}, half_sel};   // LH
            3'b010:  return rdata;                            // LW
            3'b100:  return {24'b0, byte_sel};                 // LBU
            3'b101:  return {16'b0, half_sel};                 // LHU
            default: return rdata;
        endcase
    endfunction

    function automatic void check_result(bit cond, string msg);
        if (cond) begin
            match_count++;
        end
        else begin
            mismatch_count++;
            `uvm_error("SB_MISMATCH", msg)
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("scoreboard summary: matches=%0d mismatches=%0d",
                                   match_count, mismatch_count), UVM_LOW)
    endfunction

endclass

`endif
