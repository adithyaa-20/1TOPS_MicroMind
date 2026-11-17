`include "header.vh"
module HazardUnit #(
    parameter REG_ADDR_WIDTH = 5,
    parameter PC_SRC_WIDTH   = 3
)(
    input wire [REG_ADDR_WIDTH-1:0] inst_19_15,
    input wire [REG_ADDR_WIDTH-1:0] inst_24_20,
    input wire [REG_ADDR_WIDTH-1:0] rd_ie,
    input wire stall_i,
    input wire stall_d,
    input wire reg_wr,
    input wire mem_r,
    input wire buffer_empty,
    input wire use_rs1,
    input wire use_rs2,
    input wire md_busy,
    input wire md_req,        // combinational "MUL/DIV op starting in IE"
    input wire branch_taken,
    input wire trap_flush,
    input wire [PC_SRC_WIDTH-1:0] pc_src,

    // ---- existing: ID-stage CSR instruction info ----
    input wire        csr_enable,      // ID-stage instruction is a CSR op
    input wire        csr_imm_sel,

    // ---- NEW: needed for CSR write->read address hazard ----
    input wire [11:0] csr_addr_id,     // ID-stage instruction's CSR address (inst[31:20])
    input wire [11:0] csr_addr_ie,     // IE-stage instruction's CSR address
    input wire        csr_enable_ie,   // IE-stage instruction is a CSR op that WRITES a CSR
                                        // (i.e. csr_enable for the instruction currently in IE)

    output reg pc_freeze,
    output reg if_id_flush,
    output reg if_id_stall,
    output reg id_ie_flush,
    output reg id_ie_stall,
    output reg flush_i,
    output reg flush_buffer,
    output reg fw_1,
    output reg fw_2
);

// Existing GPR-based CSR hazard (csrrs/csrrc/csrrw's rs1 depends on a
// pending GPR write) -- unchanged.
wire csr_raw_hazard =
        csr_enable && !csr_imm_sel &&
        (inst_19_15 == rd_ie) &&
        (rd_ie != {REG_ADDR_WIDTH{1'b0}}) &&
        reg_wr;

// NEW: CSR-address write-after-write / read-after-write hazard.
// Any CSR instruction currently in ID (csr_enable) that touches the SAME
// CSR address as a CSR instruction currently in IE (csr_enable_ie) must
// stall until the IE instruction's write has committed to the CSR file,
// otherwise a combinational CSR read in CsrUnit.v can return the stale
// pre-write value (e.g. csrrw mtvec,t1 immediately followed by csrr
// t3,mtvec reading the OLD mtvec instead of the just-written one).
wire csr_addr_hazard =
        csr_enable &&
        csr_enable_ie &&
        (csr_addr_id == csr_addr_ie);

always @(*) begin
    // default values
    pc_freeze     = 1'b0;
    if_id_flush   = 1'b0;
    if_id_stall   = 1'b0;
    id_ie_flush   = 1'b0;
    id_ie_stall   = 1'b0;
    flush_buffer  = 1'b0;
    flush_i       = 1'b0;

    // Control hazard / trap
    if (trap_flush || branch_taken || (pc_src == `PC_TARGET) || (pc_src == `JALR_PC) || (pc_src == `MRET_PC) ) begin
        if_id_flush  = 1'b1;
        id_ie_flush  = 1'b1;
        flush_buffer = 1'b1;
        flush_i = 1'b1;
        //pc_freeze    = 1'b1;   // ADD THIS — don't let fetch race ahead on the stale PC
end

    // Mult/Div busy (md_req catches the load cycle before md_busy,
    // which is registered, has a chance to go high)
    else if (md_busy || md_req) begin
        if_id_stall = 1'b1;
        id_ie_stall = 1'b1;
        pc_freeze   = 1'b1;
    end
    // Load-use hazard
    else if (((use_rs1 && (inst_19_15 == rd_ie)) ||
              (use_rs2 && (inst_24_20 == rd_ie))) &&
              (rd_ie != {REG_ADDR_WIDTH{1'b0}}) &&
              reg_wr && mem_r) begin
        if (stall_d) begin
            // AXI read still in flight -- hold everything, as before.
            if_id_stall = 1'b1;
            pc_freeze   = 1'b1;
            id_ie_stall = 1'b1;
        end
        else begin
            // load_data just became valid this edge (stall_d has dropped,
            // the same cycle DataBus_AXI4Lite's just_completed pulses).
            // Let the load's IE slot advance so reg_wr_commit fires and
            // the write actually lands in RegisterFile this edge -- but
            // insert a bubble into IE instead of letting the waiting
            // consumer (still parked in ID) advance into it.
            // RegisterFile has no read-during-write bypass, so the
            // consumer's rs1/rs2 combinational read must happen on the
            // cycle AFTER this write lands, not the same edge.
            if_id_stall = 1'b1;   // keep the consumer parked in ID
            pc_freeze   = 1'b1;
            id_ie_stall = 1'b0;   // let load retire -> reg_wr_commit fires
            id_ie_flush = 1'b1;   // ...into a bubble, not the consumer
        end
    end
    // NEW: CSR address write-after-write / read-after-write hazard.
    // Checked ahead of the GPR-based csr_raw_hazard so a same-address
    // CSR-to-CSR dependency always stalls even if there's no GPR overlap.
    else if (csr_addr_hazard) begin
        if_id_stall = 1'b1;
        pc_freeze   = 1'b1;
        id_ie_flush = 1'b1;
    end
    // CSR read-after-write hazard (GPR-based)
    else if (csr_raw_hazard) begin
        if_id_stall = 1'b1;
        pc_freeze   = 1'b1;
        id_ie_flush = 1'b1;
    end
    // Data stall
    else if (stall_d) begin
        if_id_stall = 1'b1;
        pc_freeze   = 1'b1;
        id_ie_stall = 1'b1;
    end
    // Instruction stall
    else if (stall_i) begin
        pc_freeze   = 1'b1;
    end
    // Buffer empty
    else begin
        if_id_stall = buffer_empty;
         id_ie_stall = buffer_empty;
        pc_freeze   = stall_i;
    end
end

// Forwarding logic (unchanged)
always @(*) begin
    fw_1 = 1'b0;
    fw_2 = 1'b0;
        if (!md_busy)
        begin
                if ((inst_19_15 == rd_ie) && use_rs1 && reg_wr && !mem_r &&
                        (rd_ie != {REG_ADDR_WIDTH{1'b0}}))
                begin
                        fw_1 = 1'b1;
                end
                if ((inst_24_20 == rd_ie) && use_rs2 && reg_wr && !mem_r &&
                        (rd_ie != {REG_ADDR_WIDTH{1'b0}}))
                begin
                        fw_2 = 1'b1;
                end
        end
end
endmodule
