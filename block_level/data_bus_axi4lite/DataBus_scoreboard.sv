//=============================================================
// DataBus_scoreboard.sv
// Independent reference model (Section 3.2): from each completed
// DataBus_mon_txn's request fields (mem_r/mem_wr/funct3/
// alu_result/rd2) and injected AXI response fields (axi_rresp/
// axi_bresp/axi_rdata_captured), recompute the misalignment
// decision, AXI address/wdata/wstrb, extracted load_data, and
// fault flags exactly as the RTL would, then compare against
// what the monitor observed the DUT actually drive.
//=============================================================

`ifndef DATABUS_SCOREBOARD_SV
`define DATABUS_SCOREBOARD_SV

class DataBus_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(DataBus_scoreboard)

    uvm_analysis_imp #(DataBus_mon_txn, DataBus_scoreboard) item_export;

    int unsigned num_checked;
    int unsigned num_mismatch;

    function new(string name = "DataBus_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        item_export = new("item_export", this);
    endfunction

    function void write(DataBus_mon_txn t);
        bit [1:0]  mem_size;
        bit        load_unsigned;
        bit [1:0]  byte_addr;
        bit        exp_misaligned;

        mem_size      = t.funct3[1:0];
        load_unsigned = t.funct3[2];
        byte_addr     = t.alu_result[1:0];

        exp_misaligned = (mem_size[1] && (byte_addr != 2'b00)) ||
                          (mem_size == 2'b01 && byte_addr[0]);

        num_checked++;

        sb_check(t.went_to_fault == exp_misaligned,
              $sformatf("F15/F16 misalignment decision: exp=%0b act=%0b (mem_size=%02b byte_addr=%02b)",
                         exp_misaligned, t.went_to_fault, mem_size, byte_addr));

        if (exp_misaligned) begin
            if (t.mem_r) begin
                sb_check(t.load_fault == 1'b1, "F15/F16/F17: misaligned load must set load_fault");
            end
            else begin
                sb_check(t.store_fault == 1'b1, "F15/F16/F17: misaligned store must set store_fault");
            end
            return;
        end

        if (t.mem_r) check_load(t, mem_size, load_unsigned, byte_addr);
        else         check_store(t, mem_size, byte_addr);

    endfunction

    //-----------------------------------------------------
    // F01-F07: load path
    //-----------------------------------------------------
    function void check_load(DataBus_mon_txn t, bit [1:0] mem_size, bit load_unsigned, bit [1:0] byte_addr);
        bit [31:0] exp_value;
        bit [7:0]  byte_sel;
        bit [15:0] half_sel;
        bit        exp_fault;

        sb_check(t.axi_araddr == t.alu_result, "F01: axi_araddr must equal alu_result");

        byte_sel = t.axi_rdata_captured[(byte_addr * 8) +: 8];
        half_sel = t.axi_rdata_captured[(byte_addr[1] * 16) +: 16];

        case (t.funct3)
            3'b000:  exp_value = {{24{byte_sel[7]}},  byte_sel};                 // LB
            3'b001:  exp_value = {{16{half_sel[15]}}, half_sel};                 // LH
            3'b010:  exp_value = t.axi_rdata_captured;                           // LW
            3'b100:  exp_value = {24'b0, byte_sel};                              // LBU
            3'b101:  exp_value = {16'b0, half_sel};                              // LHU
            default: exp_value = t.axi_rdata_captured;
        endcase

        exp_fault = (t.axi_rresp != 2'b00);

        if (exp_fault) begin
            sb_check(t.load_fault == 1'b1, "F04: non-OKAY rresp must set load_fault");
            sb_check(t.load_data  == 32'h0, "F04: load_data must be 0 on read error");
        end
        else begin
            sb_check(t.load_fault == 1'b0, "F03: OKAY rresp must clear load_fault");
            sb_check(t.load_data  == exp_value,
                  $sformatf("F03/F05/F06/F07: load_data mismatch exp=0x%08h act=0x%08h funct3=%03b byte_addr=%02b",
                             exp_value, t.load_data, t.funct3, byte_addr));
        end
    endfunction

    //-----------------------------------------------------
    // F08-F14: store path
    //-----------------------------------------------------
    function void check_store(DataBus_mon_txn t, bit [1:0] mem_size, bit [1:0] byte_addr);
        bit [31:0] exp_wdata;
        bit [3:0]  exp_wstrb;
        bit        exp_fault;

        sb_check(t.axi_awaddr == t.alu_result, "F08: axi_awaddr must equal alu_result");

        case (mem_size)
            2'b00: begin // byte
                case (byte_addr)
                    2'b00:   exp_wstrb = 4'b0001;
                    2'b01:   exp_wstrb = 4'b0010;
                    2'b10:   exp_wstrb = 4'b0100;
                    default: exp_wstrb = 4'b1000;
                endcase
                exp_wdata = {4{t.rd2[7:0]}};
            end
            2'b01: begin // half
                exp_wstrb = byte_addr[1] ? 4'b1100 : 4'b0011;
                exp_wdata = {2{t.rd2[15:0]}};
            end
            default: begin // word
                exp_wstrb = 4'b1111;
                exp_wdata = t.rd2;
            end
        endcase

        sb_check(t.axi_wstrb == exp_wstrb,
              $sformatf("F09/F10/F11: wstrb mismatch exp=%04b act=%04b size=%02b addr_lo=%02b",
                         exp_wstrb, t.axi_wstrb, mem_size, byte_addr));
        sb_check(t.axi_wdata == exp_wdata,
              $sformatf("F09/F10/F11: wdata mismatch exp=0x%08h act=0x%08h", exp_wdata, t.axi_wdata));

        exp_fault = (t.axi_bresp != 2'b00);
        if (exp_fault) sb_check(t.store_fault == 1'b1, "F14: non-OKAY bresp must set store_fault");
        else            sb_check(t.store_fault == 1'b0, "F14: OKAY bresp must clear store_fault");
    endfunction

    //-----------------------------------------------------
    // Shared pass/fail helper
    //-----------------------------------------------------
    function void sb_check(bit cond, string msg);
        if (!cond) begin
            num_mismatch++;
            `uvm_error("SCB", msg)
        end
        else begin
            `uvm_info("SCB", $sformatf("PASS: %s", msg), UVM_HIGH)
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB", $sformatf("Scoreboard summary: checked=%0d mismatches=%0d",
                                     num_checked, num_mismatch),
                   UVM_LOW)
        if (num_mismatch != 0)
            `uvm_error("SCB", $sformatf("%0d scoreboard mismatches detected", num_mismatch))
    endfunction

endclass

`endif // DATABUS_SCOREBOARD_SV
