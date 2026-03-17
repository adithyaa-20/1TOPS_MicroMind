module Result_Mux(
   input wire [31:0] ALU_RESULT;
   input wire [31:0] RD_MEM;
   input wire [31:0] PC_NEXT;
   input wire [31:0] PC_TARGET;
   input wire [31:0] IMM_EX;
   input wire [31:0] M/D_RESULT;
   input wire [31:0] CSR_RDATA;
   input wire [2:0] RESULT_SRC;
   output reg [31:0] RESULT;

)

always @(*) begin
  case(RESULT_SRC):
     3'b000:RESULT<=ALU_RESULT;
     3'b001:RESULT<=RD_MEM;
     3'b010:RESULT<=PC_NEXT;
     3'b011:RESULT<=PC_TARGET;
     3'b100:RESULT<=IMM_EX;
     3'b101:RESULT<=M/D_RESULT;
     3'b110:RESULT<=CSR_RDATA;
     default:RESULT=32'b0;
  endcase
end
endmodule
 