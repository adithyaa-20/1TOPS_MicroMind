module control_unit (
input wire [6:0] op_code,
input wire [2:0] fn_3,
input wire [6:0] fn_7,
output reg [6:0] op_code_id,
output reg [2:0] fn_3_id,
output reg [2:0] result_src,
output reg mem_wr,
output reg mem_r,
output reg [5:0] alu_ctrl,
output reg alu_src,
output reg reg_wr,
output reg use_rs1,
output reg use_rs2,
output reg [2:0] imm_src);

always@(*) begin

//default value	
	mem_wr = 0;
	mem_r = 0;
	alu_src = 0;
	reg_wr = 0;
	imm_src = 3'b000;
	alu_ctrl = 6'b000000;
	result_src = 3'b000;
	use_rs1 = 0;
	use_rs2 = 0;
	op_code_id = 7'b0000000;
    fn_3_id = 3'b000;

// R-TYPE
	if (op_code == 7'b0110011) begin
		reg_wr = 1;
		alu_src = 0;
		use_rs1 = 1;
		use_rs2 = 1;
		result_src = 3'b000;
		op_code_id = op_code;
		fn_3_id = fn_3;
		
		case (fn_3)
			3'b000: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000001; //add
				else if (fn_7 == 7'b0000001) 
					alu_ctrl = 6'b100011; //mul
				else if (fn_7 == 7'b0100000) 
					alu_ctrl = 6'b000010; //sub
			end
			3'b100: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000011; //xor
				else if (fn_7 == 7'b0000001) 
					alu_ctrl = 6'b100100; //div
			end
			3'b110: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000100; //or
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b100101; //rem
			end
			3'b111: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000101; //and
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b100110; //remu
			end
			3'b001: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000110; //sll
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b100111; //mulh
			end	
			3'b101: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b000111; //srl
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b101000; //divu
				else if (fn_7 == 7'b0100000) 
					alu_ctrl = 6'b001000; //sra
			end
			3'b010: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b001001; //slt
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b101001; //mulsu
			end
			3'b011: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b001010; //sltu
				else if (fn_7 == 7'b0000001)
					alu_ctrl = 6'b101010; //mulu
			end
		endcase
	end

// I-TYPE
	else if (op_code == 7'b0010011) begin
		reg_wr = 1;
		alu_src = 1;
		use_rs1 = 1;
		imm_src = 3'b000;
		result_src = 3'b000;
		op_code_id = op_code;
		fn_3_id = fn_3;
			
		case(fn_3)
			3'b000: alu_ctrl = 6'b001011; //addi
			3'b100: alu_ctrl = 6'b001100; //xori
			3'b110: alu_ctrl = 6'b001101; //ori
			3'b111: alu_ctrl = 6'b001110; //andi
			3'b001: alu_ctrl = 6'b001111; //slli
			3'b101: begin
				if (fn_7 == 7'b0000000)
					alu_ctrl = 6'b010000; //srli
				else if (fn_7 == 7'b0100000)
					alu_ctrl = 6'b010001; //srai
			end
			3'b010: alu_ctrl = 6'b010010; //slti
			3'b011: alu_ctrl = 6'b010011; //sltiu
		endcase
	end

// LOAD
	else if (op_code == 7'b0000011) begin
		reg_wr = 1;
		mem_r = 1;
		alu_src = 1;
		use_rs1 = 1;
		imm_src = 3'b000;
		result_src = 3'b001;
		op_code_id = op_code;
		fn_3_id = fn_3;
			
		case(fn_3)
			3'b000: alu_ctrl = 6'b010100;
			3'b001: alu_ctrl = 6'b010101;
			3'b010: alu_ctrl = 6'b010110;
			3'b100: alu_ctrl = 6'b010111;
			3'b101: alu_ctrl = 6'b011000;
		endcase
	end

// STORE
	else if (op_code == 7'b0100011) begin
		mem_wr = 1;
		alu_src = 1;
		use_rs1 = 1;
		use_rs2 = 1;
		imm_src = 3'b001;
		op_code_id = op_code;
		fn_3_id = fn_3;
			
		case(fn_3)
			3'b000: alu_ctrl = 6'b011001;
			3'b001: alu_ctrl = 6'b011010;
			3'b010: alu_ctrl = 6'b011011;
		endcase
	end

// BRANCH
	else if (op_code == 7'b1100011) begin
		alu_src = 0;
		use_rs1 = 1;
		use_rs2 = 1;
		imm_src = 3'b010;
		op_code_id = op_code;
		fn_3_id = fn_3;
		
		case(fn_3)
			3'b000: alu_ctrl = 6'b011100;
			3'b001: alu_ctrl = 6'b011101;
			3'b100: alu_ctrl = 6'b011110;
			3'b101: alu_ctrl = 6'b011111;
			3'b110: alu_ctrl = 6'b100000;
			3'b111: alu_ctrl = 6'b100001;
		endcase
	end

// LUI
	else if (op_code == 7'b0110111) begin
		reg_wr = 1;
		imm_src = 3'b011;
		result_src = 3'b100;
		op_code_id = op_code;
	end	

// AUIPC
	else if (op_code == 7'b0010111) begin
		reg_wr = 1;
		imm_src = 3'b100;
		result_src = 3'b011;
		op_code_id = op_code;
	end	

// JAL
	else if (op_code == 7'b1101111) begin
		reg_wr = 1;
		imm_src = 3'b101;
		result_src = 3'b010;
		op_code_id = op_code;
	end	

// JALR
	else if (op_code == 7'b1100111) begin
		if (fn_3 == 3'b000) begin
			reg_wr = 1;
			alu_src = 1;
			use_rs1 = 1;
			imm_src = 3'b110;
			result_src = 3'b010;
			op_code_id = op_code;
			fn_3_id = fn_3;
			alu_ctrl = 6'b100010;
		end
	end

end
endmodule