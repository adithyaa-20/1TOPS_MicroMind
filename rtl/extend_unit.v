module extend_unit(
input wire [31:7] imm,  	// Immediate value from the decoder 
input wire [2:0]  imm_src,	// Select line used to slect the type of Immediate instruction and extending the bits  
output reg [31:0] imm_ex	// Extended value
); 

	always @(*) begin
		case(imm_src)
			3'b000: imm_ex = {{20{imm[31]}}, imm[31:20]};			        		    // I-Type Extending hbd
			3'b001: imm_ex = {{20{imm[31]}}, imm[31:25] , imm[11:7]};	        		// S-Type Extending
			3'b010: imm_ex = {{20{imm[31]}}, imm[7], imm[30:25], imm[11:8], 1'b0};		// B-Type Extending 
			3'b011: imm_ex = {imm[31:12], 12'b0};							    	    // U-Type Extending  LUI
			3'b100: imm_ex = {{20{imm[31]}}, imm[31:20]};								// U-Type Extending  AUIPC
			3'b101: imm_ex = {{12{imm[31]}, imm[12:19], imm[20], imm[21:30], 1'b0}};	// J-Type Extending JAL
			3'b110: imm_ex = {{20{imm[31]}}, imm[31:20]};								// I-Type Extending JALR
			default: imm_ex = 32'bx;
		endcase
	end
endmodule