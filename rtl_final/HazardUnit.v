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
    input wire md_req,        // NEW: combinational "MUL/DIV op starting in IE"
    input wire branch_taken,
    input wire trap_flush,
    input wire [PC_SRC_WIDTH-1:0] pc_src,
    input wire csr_enable,
    input wire csr_imm_sel,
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
wire csr_raw_hazard =
        csr_enable && !csr_imm_sel &&
        (inst_19_15 == rd_ie) &&
        (rd_ie != {REG_ADDR_WIDTH{1'b0}}) &&
        reg_wr;
always @(*) begin
    // default values
    pc_freeze     = 1'b0;
    if_id_flush   = 1'b0;
    if_id_stall   = 1'b0;
    id_ie_flush   = 1'b0;
    id_ie_stall   = 1'b0;
    flush_buffer  = 1'b0;
    flush_i       = 1'b0;
    fw_2          = 1'b0;
    // Control hazard / trap
    if (trap_flush || branch_taken || (pc_src == `PC_TARGET) || (pc_src == `JALR_PC) || (pc_src == `MRET_PC) ) begin
        if_id_flush  = 1'b1;
        id_ie_flush  = 1'b1;
        flush_buffer = 1'b1;
        flush_i = 1'b1;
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
    // CSR read-after-write hazard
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
    // Forwarding logic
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
