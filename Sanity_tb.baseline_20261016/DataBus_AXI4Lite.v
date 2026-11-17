`include "header.vh"

module DataBus_AXI4Lite #(
    parameter integer ADDR_WIDTH  = 32,
    parameter integer DATA_WIDTH  = 32,
    parameter integer STATE_WIDTH = 3
)(
    input  wire                    clk,
    input  wire                    rst_n,

    //---------------------------------------------------------
    // CPU Interface
    //---------------------------------------------------------
    input  wire                    mem_r,
    input  wire                    mem_wr,
    input  wire [2:0]              funct3,       // RISC-V funct3 field for load/store instructions

    input  wire [ADDR_WIDTH-1:0]   alu_result,
    input  wire [DATA_WIDTH-1:0]   rd2,

    output reg  [DATA_WIDTH-1:0]   load_data,

    output wire                    stall_d,

    output reg                     load_fault,
    output reg                     store_fault,

    output wire                    misalign_load,
    output wire                    misalign_store,

    //---------------------------------------------------------
    // AXI4-Lite Read Address Channel
    //---------------------------------------------------------
    output reg  [ADDR_WIDTH-1:0]   axi_araddr,
    output reg                     axi_arvalid,
    input  wire                    axi_arready,

    //---------------------------------------------------------
    // AXI4-Lite Read Data Channel
    //---------------------------------------------------------
    input  wire [DATA_WIDTH-1:0]   axi_rdata,
    input  wire [1:0]              axi_rresp,
    input  wire                    axi_rvalid,
    output wire                    axi_rready,

    //---------------------------------------------------------
    // AXI4-Lite Write Address Channel
    //---------------------------------------------------------
    output reg  [ADDR_WIDTH-1:0]   axi_awaddr,
    output reg                     axi_awvalid,
    input  wire                    axi_awready,

    //---------------------------------------------------------
    // AXI4-Lite Write Data Channel
    //---------------------------------------------------------
    output reg [DATA_WIDTH-1:0]    axi_wdata,
    output reg [(DATA_WIDTH/8)-1:0] axi_wstrb,
    output reg                     axi_wvalid,
    input  wire                    axi_wready,

    //---------------------------------------------------------
    // AXI4-Lite Write Response Channel
    //---------------------------------------------------------
    input  wire [1:0]              axi_bresp,
    input  wire                    axi_bvalid,
    output wire                    axi_bready
);

//---------------------------------------------------------
// FSM States
//---------------------------------------------------------

localparam [STATE_WIDTH-1:0] IDLE       = 3'd0;
localparam [STATE_WIDTH-1:0] READ_ADDR  = 3'd1;
localparam [STATE_WIDTH-1:0] READ_DATA  = 3'd2;
localparam [STATE_WIDTH-1:0] WRITE_REQ  = 3'd3;
localparam [STATE_WIDTH-1:0] WRITE_RESP = 3'd4;
localparam [STATE_WIDTH-1:0] FAULT      = 3'd5;  // misaligned access: never touches the AXI bus

reg [STATE_WIDTH-1:0] state;

//---------------------------------------------------------
// Access Size Decode (store path + misalignment check only)
// funct3[1:0]: 00=byte, 01=half, 10=word
// Stores (SB/SH/SW) never need funct3[2], so mem_size alone
// is sufficient for WSTRB/write-data generation.
//---------------------------------------------------------

wire [1:0] mem_size = funct3[1:0];

//---------------------------------------------------------
// Internal Registers
//---------------------------------------------------------

// Write handshake completion flags
reg aw_hs_done;
reg w_hs_done;

// Latched at request time so extraction is stable through the multi-cycle read.
// Full funct3 is latched (rather than a decomposed size/unsigned pair) so the
// extraction logic below can decode directly against the RISC-V encoding
// (LB/LH/LW/LBU/LHU), matching the ISA one-to-one.
reg [2:0] load_funct3_r;
reg [1:0] load_byte_addr;

//---------------------------------------------------------
// AXI Ready Signals
//---------------------------------------------------------

assign axi_rready = (state == READ_DATA);

assign axi_bready = (state == WRITE_RESP);

//---------------------------------------------------------
// Pipeline Stall
//---------------------------------------------------------
// FIX (this revision): stall_d must stay asserted for exactly one
// extra cycle after the AXI handshake completes, because load_data
// is written via a nonblocking assignment on that same completing
// edge and is therefore not actually valid/visible until the cycle
// AFTER completion. Dropping stall_d on the completing cycle itself
// (state != IDLE check alone, or a naive "release immediately on
// rvalid&&rready" version) let the IE register advance one cycle too
// early, so the writeback fired using the NEXT instruction's rd /
// result_src_ie against a load_data that hadn't landed yet -- e.g.
// LW x11 reading back 0x00000000 instead of the just-stored
// 0x11223344.
//
// just_completed is a one-cycle pulse: it goes high the cycle AFTER
// the handshake completes (i.e. exactly the cycle load_data becomes
// valid and state has already rolled over to IDLE). During that one
// cycle, the raw (state != IDLE) term is false, but mem_r/mem_wr are
// still stale-true (IE hasn't advanced yet) -- just_completed
// suppresses that stale term so stall_d can finally drop, IE
// advances, and the correct writeback happens with the now-valid
// load_data. On the very next cycle, just_completed has already
// decayed back to 0, so a genuinely new load/store dispatched by the
// (now-advanced) IE register is stalled/dispatched normally again.
//
// BUGFIX (previous revision): a second, one-cycle-further-delayed
// flag (`just_completed_d`) was ANDed into this same suppression
// window, extending it to TWO cycles instead of one. On that second
// cycle, a brand-new instruction already resident in IE (which may
// itself be a genuine, unrelated load/store) was blocked from
// dispatching to the AXI bus -- and because stall_d was also held
// low that same cycle, the pipeline did NOT wait for it either. The
// result: that load/store was silently skipped. If it was a load,
// its destination register never received a new value and was left
// holding a stale value from a completely unrelated earlier
// instruction, with no exception and no visible symptom until that
// stale value was consumed much later (e.g. as a jump-table index),
// at which point an unrelated, misleading fault would surface far
// downstream of the actual bug. Removed `just_completed_d` entirely;
// only the single-cycle `just_completed` suppression described above
// is required or correct here.
//---------------------------------------------------------
// canary — top of DataBus_AXI4Lite.v, outside any always block
initial $display("CANARY_DATABUS_V8 file=%m compiled_at_%0t", $time);
reg just_completed;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        just_completed   <= 1'b0;
    end else begin
        just_completed   <= (state == READ_DATA  && axi_rvalid && axi_rready) ||
                             (state == WRITE_RESP && axi_bvalid && axi_bready);
    end
end

assign stall_d = (state != IDLE) ||
                  ((mem_r || mem_wr) && !just_completed);
//---------------------------------------------------------
// Write-path handshake look-ahead (avoids an extra cycle when
// both AW and W handshakes complete on the same clock edge)
//---------------------------------------------------------

wire aw_done_now = aw_hs_done || (axi_awvalid && axi_awready);
wire w_done_now  = w_hs_done  || (axi_wvalid  && axi_wready);

//---------------------------------------------------------
// Misaligned Access Detection
// Half accesses must be 2-byte aligned, word accesses 4-byte
// aligned. Byte accesses are always aligned. Checked before
// ever asserting ARVALID/AWVALID so a misaligned access never
// reaches the AXI bus.
//---------------------------------------------------------

wire misaligned = (mem_size[1]        && (alu_result[1:0] != 2'b00)) ||
                  ((mem_size == `MEM_SIZE_HALF) && alu_result[0]);

assign misalign_load  = mem_r  && misaligned;
assign misalign_store = mem_wr && misaligned;

//---------------------------------------------------------
// Byte-Lane / WSTRB Generation (combinational)
// NOTE: assumes DATA_WIDTH == 32 (4 byte lanes). Extend the case
// statements below if a wider data bus is ever needed.
//---------------------------------------------------------

reg [(DATA_WIDTH/8)-1:0] wstrb_gen;
reg [DATA_WIDTH-1:0]     wdata_gen;

always @*
begin
    case(mem_size)

        `MEM_SIZE_BYTE:
        begin
            case(alu_result[1:0])
                2'b00:   wstrb_gen = `WSTRB_BYTE0;
                2'b01:   wstrb_gen = `WSTRB_BYTE1;
                2'b10:   wstrb_gen = `WSTRB_BYTE2;
                default: wstrb_gen = `WSTRB_BYTE3;
            endcase
            wdata_gen = {4{rd2[7:0]}};
        end

        `MEM_SIZE_HALF:
        begin
            case(alu_result[1])
                1'b0:    wstrb_gen = `WSTRB_HALF_LOW;
                default: wstrb_gen = `WSTRB_HALF_HIGH;
            endcase
            wdata_gen = {2{rd2[15:0]}};
        end

        default: // word
        begin
            wstrb_gen = {(DATA_WIDTH/8){1'b1}};
            wdata_gen = rd2;
        end

    endcase
end

//---------------------------------------------------------
// Load Data Extraction (combinational)
// Decoded directly against the latched funct3 (LB/LH/LW/LBU/LHU),
// following the RISC-V encoding one-to-one instead of recombining
// a separate size + unsigned pair.
//
// funct3   Instruction
// 000      LB
// 001      LH
// 010      LW
// 100      LBU
// 101      LHU
//
// NOTE: assumes DATA_WIDTH == 32, same as the WSTRB generation.
// The bit-select below assumes an aligned access (load_byte_addr
// is 00/10 for half, 00 for word), which holds today because
// misaligned accesses are trapped in FAULT before ever reaching
// the AXI bus. If misaligned loads are ever permitted in the
// future, this selection logic will need to handle byte_addr
// values of 01/11 for halfwords as well.
//---------------------------------------------------------

wire [7:0]  load_byte_sel = axi_rdata[(load_byte_addr * 8) +: 8];
wire [15:0] load_half_sel = axi_rdata[(load_byte_addr[1] * 16) +: 16];

reg [DATA_WIDTH-1:0] load_value_ext;

always @*
begin
    case(load_funct3_r)
        3'b000:  load_value_ext = {{24{load_byte_sel[7]}},  load_byte_sel};  // LB
        3'b001:  load_value_ext = {{16{load_half_sel[15]}}, load_half_sel};  // LH
        3'b010:  load_value_ext = axi_rdata;                                 // LW
        3'b100:  load_value_ext = {24'b0, load_byte_sel};                    // LBU
        3'b101:  load_value_ext = {16'b0, load_half_sel};                    // LHU
        default: load_value_ext = axi_rdata;                                 // unreachable for valid loads
    endcase
end

//---------------------------------------------------------
// Main FSM
//---------------------------------------------------------

always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin

        //--------------------------------------------------
        // FSM
        //--------------------------------------------------

        state <= IDLE;

        //--------------------------------------------------
        // Read Address Channel
        //--------------------------------------------------

        axi_araddr  <= {ADDR_WIDTH{1'b0}};
        axi_arvalid <= 1'b0;

        //--------------------------------------------------
        // Write Address Channel
        //--------------------------------------------------

        axi_awaddr  <= {ADDR_WIDTH{1'b0}};
        axi_awvalid <= 1'b0;

        //--------------------------------------------------
        // Write Data Channel
        //--------------------------------------------------

        axi_wdata   <= {DATA_WIDTH{1'b0}};
        axi_wstrb   <= {(DATA_WIDTH/8){1'b0}};
        axi_wvalid  <= 1'b0;

        //--------------------------------------------------
        // Handshake Flags
        //--------------------------------------------------

        aw_hs_done <= 1'b0;
        w_hs_done  <= 1'b0;

        load_funct3_r  <= 3'b000;
        load_byte_addr <= 2'b00;

        load_data   <= {DATA_WIDTH{1'b0}};
        load_fault  <= 1'b0;
        store_fault <= 1'b0;

    end
    else
    begin

        //--------------------------------------------------
        // Default: load_fault / store_fault are 1-cycle pulses.
        // Clear them every cycle here; the branches below
        // re-assert 1'b1 only on the cycle a fault actually
        // occurs (an error response in READ_DATA / WRITE_RESP).
        // Misaligned accesses do NOT assert these: they are
        // reported solely through misalign_load / misalign_store,
        // so TrapHandler sees one trap, not a second access-fault
        // trap one cycle later.
        //--------------------------------------------------

        load_fault  <= 1'b0;
        store_fault <= 1'b0;

        case(state)
                IDLE:
        begin

            axi_arvalid <= 1'b0;
            axi_awvalid <= 1'b0;
            axi_wvalid  <= 1'b0;

            //------------------------------------------------
            // READ REQUEST
            //------------------------------------------------
            if(mem_r && !just_completed)
            begin

                if(misaligned)
                begin
                    // FIX: load_fault no longer asserted here;
                    // misalign_load already raises the trap.
                    load_data  <= {DATA_WIDTH{1'b0}};
                    state      <= FAULT;
                end
                else
                begin

                    axi_araddr  <= alu_result;
                    axi_arvalid <= 1'b1;

                    load_funct3_r  <= funct3;
                    load_byte_addr <= alu_result[1:0];

                    state <= READ_ADDR;

                end

            end

            //------------------------------------------------
            // WRITE REQUEST
            //------------------------------------------------

            else if(mem_wr && !just_completed)
            begin

                if(misaligned)
                begin
                    // FIX: store_fault no longer asserted here;
                    // misalign_store already raises the trap.
                    state       <= FAULT;
                end
                else
                begin

                    axi_awaddr  <= alu_result;
                    axi_awvalid <= 1'b1;

                    axi_wdata   <= wdata_gen;
                    axi_wstrb   <= wstrb_gen;
                    axi_wvalid  <= 1'b1;

                    aw_hs_done <= 1'b0;
                    w_hs_done  <= 1'b0;

                    state <= WRITE_REQ;

                end

            end

        end

        //---------------------------------------------------------
        // READ ADDRESS
        //---------------------------------------------------------

        READ_ADDR:
        begin

            if(axi_arvalid && axi_arready)
            begin

                axi_arvalid <= 1'b0;

                state <= READ_DATA;

            end

        end

        //---------------------------------------------------------
        // READ DATA
        //---------------------------------------------------------

        READ_DATA:
        begin

            if(axi_rvalid && axi_rready)
            begin

                //--------------------------------------------
                // Successful Read
                //--------------------------------------------
                if(axi_rresp == `AXI_RESP_OKAY)
                begin
                    load_data  <= load_value_ext;
                end
                //--------------------------------------------
                // Read Error
                //--------------------------------------------
                else
                begin
                    load_data  <= {DATA_WIDTH{1'b0}};
                    load_fault <= 1'b1;
                end

                state <= IDLE;

            end

        end

        //---------------------------------------------------------
        // WRITE REQUEST
        //---------------------------------------------------------

        WRITE_REQ:
        begin

            //------------------------------------------------
            // Address Handshake
            //------------------------------------------------

            if(!aw_hs_done)
            begin
                if(axi_awvalid && axi_awready)
                begin
                    axi_awvalid <= 1'b0;
                    aw_hs_done  <= 1'b1;
                end
            end

            //------------------------------------------------
            // Write Data Handshake
            //------------------------------------------------
            if(!w_hs_done)
            begin
                if(axi_wvalid && axi_wready)
                begin
                    axi_wvalid <= 1'b0;
                    w_hs_done  <= 1'b1;
                end
            end

            //------------------------------------------------
            // Both Handshakes Completed
            //------------------------------------------------
            if(aw_done_now && w_done_now)
            begin
                state <= WRITE_RESP;
            end

        end

        //---------------------------------------------------------
        // WRITE RESPONSE
        //---------------------------------------------------------

        WRITE_RESP:
        begin

            if(axi_bvalid && axi_bready)
            begin

                //--------------------------------------------
                // Successful Write
                //--------------------------------------------
                if(axi_bresp == `AXI_RESP_OKAY)
                begin
                    // store_fault already defaulted to 0 above
                end
                //--------------------------------------------
                // Write Error
                //--------------------------------------------
                else
                begin
                    store_fault <= 1'b1;
                end

                state <= IDLE;

            end

        end

        //---------------------------------------------------------
        // FAULT (misaligned access — held for stall_d consistency,
        // never touched the AXI bus)
        //---------------------------------------------------------

        FAULT:
        begin
            state <= IDLE;
        end

        //---------------------------------------------------------
        // DEFAULT
        //---------------------------------------------------------

        default:
        begin
            state <= IDLE;
        end

        endcase

    end

end
// ---- TEMP DEBUG: data-bus read monitor (no $time dependence) ----
always @(posedge clk) begin
    if (state==READ_DATA && axi_rvalid && axi_rready) begin
        $display("[DRD] araddr=%h rdata=%h funct3=%b", axi_araddr, axi_rdata, load_funct3_r);
        if ((^axi_rdata) === 1'bx)
            $display("[DRD] ^^^ X on read data above");
    end
end
// ---- END TEMP DEBUG ----
endmodule
