module if_id_register(
    input wire [31:0] instr_out_in,
    input wire [31:0] Pc_out_in,
    input wire [31:0] PC_NEXT_IN,
    input wire Buffer_Empty_in,
    input wire RST,
    input wire CLK,
    input wire IF/ID_FLUSH(MUX),
    input wire IF/ID_STALL,
    output reg [31:0] INST_OUT,
    output reg [31:0] PC_out,
    output reg [31:0] PC_NEXT,
    output reg Buffer_Empty'
    output reg [4:0] INST_19_15,
    output reg [4:0] INST_24_20);
always @ (posedge CLK or posedge RST)
 begin
     if(RST) begin                          // Starts from the first
           Buffer_Empty <= 1'b1;
           INST_out <= 32'b0;
           PC_out <= 32'b0;
           PC_NEXT <= 32'b0;
     end 
     else if (IF/ID_FLUSH(MUX)) begin        // Clears all the instructions
           Buffer_Empty <= 1'b1;
           INST_out <= 32'b0;
           PC_out <= 32'b0;
           PC_NEXT <= 32'b0;
     end
     else if (!IF/ID_STALL) begin            // Retain the current instruction
           Buffer_Empty <= Buffer_Empty_in;
           INST_out <= INST_out_in;
           PC_out <= PC_out_in;
           PC_NEXT <= PC_NEXT_IN;
     end
  end
assign INST_19_15 = INST_out[19:15];
assign INST_24_20 = INST_out[24:20] 
endmodule
         