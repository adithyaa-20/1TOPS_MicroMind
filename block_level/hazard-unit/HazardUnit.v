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
    input wire branch_taken,
    input wire trap_flush,
    input wire [PC_SRC_WIDTH-1:0] pc_src,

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
    if (trap_flush || branch_taken || (pc_src == `MRET_PC) ) begin
        if_id_flush  = 1'b1;
        id_ie_flush  = 1'b1;
        flush_buffer = 1'b1;
        flush_i = 1'b1;
    end

    // Mult/Div busy
    else if (md_busy) begin
        if_id_stall = 1'b1;
        id_ie_stall = 1'b1;
        pc_freeze   = 1'b1;
    end

    // Load-use hazard
    else if (((use_rs1 && (inst_19_15 == rd_ie)) ||
              (use_rs2 && (inst_24_20 == rd_ie))) &&
              (rd_ie != {REG_ADDR_WIDTH{1'b0}}) &&
              reg_wr && mem_r) begin

        if_id_stall = 1'b1;
        pc_freeze   = 1'b1;
        id_ie_flush = 1'b1;
    end

    // Instruction stall
    else if (stall_i) begin
        pc_freeze   = 1'b1;
    end

    // Data stall
    else if (stall_d) begin
        if_id_stall = 1'b1;
        pc_freeze   = 1'b1;
        id_ie_stall = 1'b1;
    end

    // Buffer empty
    else if (buffer_empty) begin
        if_id_stall = 1'b1;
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
