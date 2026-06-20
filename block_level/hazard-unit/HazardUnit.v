//======================================================================================================================
//Algorithm Flow chart
//======================================================================================================================
/*
                        +---------------------------+
                        |         START             |
                        +---------------------------+
                                    |
                                    v
                        +---------------------------+
                        |   Set ALL outputs = 0     |
                        |   (Safe Default State)    |
                        +---------------------------+
                                    |
                                    v
                   +----------------------------------+
                   |  Is TRAP or BRANCH/JUMP taken?  |
                   |  (trap_flush OR pc_src != NEXT) |
                   +----------------------------------+
                          |               |
                         YES              NO
                          |               |
                          v               v
              +--------------------+    +----------------------------------+
              | FLUSH PIPELINE     |    |      Is Multiply/Divide BUSY?    |
              | - if_id_flush  = 1 |    |           (md_busy == 1)         |
              | - id_ie_flush  = 1 |    +----------------------------------+
              | - flush_buffer = 1 |           |               |
              +--------------------+          YES              NO
                          |                    |               |
                          |                    v               v
                          |        +-------------------+   +-------------------------------------------+
                          |        | FREEZE PIPELINE   |   |  Is LOAD-USE HAZARD present?              |
                          |        | - pc_freeze   = 1 |   |  (rs1 or rs2 matches rd_ie                |
                          |        | - if_id_stall = 1 |   |   AND instruction is a LOAD (mem_r == 1)) |
                          |        +-------------------+   +-------------------------------------------+
                          |                    |                  |              |
                          |                    |                 YES             NO
                          |                    |                  |              |
                          |                    |                  v              v
                          |                    |     +--------------------+   +----------------------+
                          |                    |     | STALL + NOP BUBBLE |   | Is INSTRUCTION STALL?|
                          |                    |     | - pc_freeze   = 1  |   |   (stall_i == 1)     |
                          |                    |     | - if_id_stall = 1  |   +----------------------+
                          |                    |     | - id_ie_flush = 1  |          |           |
                          |                    |     | (flush bcoz same   |          |           |
                          |                    |     |  inst may execute  |          |           |
                          |                    |     |       again)       |          |           |           
                          |                    |     +--------------------+         YES          NO
                          |                    |                  |                  |           |
                          |                    |                  |                  v           v
                          |                    |                  |     +-------------------+  +------------------+
                          |                    |                  |     | FREEZE FETCH      |  | Is DATA STALL?   |
                          |                    |                  |     | - pc_freeze   = 1 |  |  (stall_d == 1)  |
                          |                    |                  |     | - if_id_stall = 1 |  +------------------+
                          |                    |                  |     +-------------------+       |           |
                          |                    |                  |                  |             YES         NO
                          |                    |                  |                  |              |           |
                          |                    |                  |                  |              v           |
                          |                    |                  |                  |  +--------------------+  |
                          |                    |                  |                  |  | FREEZE FETCH+DECODE|  |
                          |                    |                  |                  |  | - pc_freeze    = 1 |  |
                          |                    |                  |                  |  | - if_id_stall  = 1 |  |
                          |                    |                  |                  |  | - id_ie_stall  = 1 |  |
                          |                    |                  |                  |  +--------------------+  |
                          |                    |                  |                  |              |           v
                          |                    |                  |                  |              |   +--------------------+
                          |                    |                  |                  |              |   | Is BUFFER EMPTY?   |
                          |                    |                  |                  |              |   |  (buffer_empty==1) |
                          |                    |                  |                  |              |   +--------------------+
                          |                    |                  |                  |              |        |         |
                          |                    |                  |                  |              |       YES        NO
                          |                    |                  |                  |              |        |         |
                          |                    |                  |                  |              |        v         |
                          |                    |                  |                  |              |  +------------+  |
                          |                    |                  |                  |              |  | STALL FETCH|  |
                          |                    |                  |                  |              |  | if_id_stall|  |
                          |                    |                  |                  |              |  |    = 1     |  |
                          |                    |                  |                  |              |  +------------+  |
                          |                    |                  |                  |              |        |         |
                          +--------------------+------------------+------------------+--------------+--------+---------+
                                                                                    |
                                                                                    v
                                                            +-----------------------------------------------+
                                                            |         FORWARDING CHECK  (Always runs)       |
                                                            +-----------------------------------------------+
                                                                        |                       |
                                                                        v                       v
                                                          +-------------------------+ +-------------------------+
                                                          | Does RS1 need forward?  | | Does RS2 need forward?  |
                                                          | rs1 == rd_ie AND        | | rs2 == rd_ie AND        |
                                                          | use_rs1 AND reg_wr      | | use_rs2 AND reg_wr      |
                                                          | AND NOT mem_r           | | AND NOT mem_r           |
                                                          | AND rd != x0            | | AND rd != x0            |
                                                          +-------------------------+ +-------------------------+
                                                                 |        |                  |        |
                                                                YES       NO                YES       NO
                                                                 |        |                  |        |
                                                                 v        v                  v        v
                                                           +--------+ +------+          +--------+ +------+
                                                           | fw_1=1 | |fw_1=0|          | fw_2=1 | |fw_2=0|
                                                           +--------+ +------+          +--------+ +------+
                                                                 |        |                  |        |
                                                                 +--------+------------------+--------+
                                                                                    |
                                                                                    v
                                                                          +------------------+
                                                                          |       END        |
                                                                          +------------------+
*/


//======================================================================================================================
//RTL CODE
//======================================================================================================================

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
    input wire trap_flush,
    input wire [PC_SRC_WIDTH-1:0] pc_src,

    output reg pc_freeze,
    output reg if_id_flush,
    output reg if_id_stall,
    output reg id_ie_flush,
    output reg id_ie_stall,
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
    fw_1          = 1'b0;
    fw_2          = 1'b0;

    // Control hazard / trap
    if (trap_flush || pc_src != `PC_NEXT_IN) begin
        if_id_flush  = 1'b1;
        id_ie_flush  = 1'b1;
        flush_buffer = 1'b1;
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
        if_id_stall = 1'b1;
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

    // Forwarding logic
    if (!md_busy && !trap_flush && (pc_src == `PC_NEXT_IN))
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
