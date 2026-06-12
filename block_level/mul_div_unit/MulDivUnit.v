`include "header.vh"

module MulDivUnit (
	input wire clk,
	input wire rst,
	input wire [5:0] alu_ctrl,
	input wire [31:0] rd_1,
	input wire [31:0] rd_2,
	output reg [31:0] md_result,
	output reg md_busy);

	wire mul_en;
	reg [63:0] product;
	reg [63:0] product_next;
	reg [63:0] m_reg;
	reg [31:0] q_reg;
	reg [5:0] count;

	assign mul_en = (alu_ctrl == `ALU_MUL) || (alu_ctrl == `ALU_MULU) || (alu_ctrl == `ALU_MULSU) || (alu_ctrl == `ALU_MULH);

	always@(posedge clk or posedge rst)
	begin
		if (rst) 
		begin
			md_result <= 32'd0;
			product <= 64'd0;
			product_next <= 64'd0;
			m_reg <= 64'd0;
			q_reg <= 32'd0;
			count <= 6'd0;
			md_busy <= 1'b0;
		end

		else 
		begin

			if (mul_en == 1'b1 && md_busy == 1'b0)
			begin
				m_reg <= {32'd0 , rd_1};
				q_reg <= rd_2;
				count <= 6'd0;
				product <= 64'd0;
				product_next <= 64'd0;
				md_busy <= 1'b1;
			end

			else if (md_busy == 1'b1)
			begin
				
				product_next = product;

				if (q_reg[0] == 1'b1)
				begin
					product_next = product + m_reg;
				end
				
				product <= product_next;
				m_reg <= m_reg<<1;
				q_reg <= q_reg>>1;
				count <= count + 1;
							

				if (count == 6'd31)
				begin
					md_busy <= 1'b0;
	
					case(alu_ctrl)
	
						`ALU_MUL:	
							md_result <= product_next[31:0];

						`ALU_MULU:
                                	       		md_result <= product_next[63:32];
                                                                           
						`ALU_MULSU:
                                       			md_result <= product_next[63:32];
	
						`ALU_MULH:
                	               	        	md_result <= product_next[63:32];
					
						default:
							md_result <= 32'd0;
					endcase
				end
			end
		end
	end
	endmodule
