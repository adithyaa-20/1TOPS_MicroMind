module alu (
    input  wire [31:0] data_1,      
    input  wire [31:0] data_2,      
    input  wire [5:0]  alu_ctrl,    

    output reg  [31:0] alu_result,  
    output reg         zero        
);

always @(*) begin
    // Default values
    alu_result = 32'b0;
    zero       = 1'b0;

    case (alu_ctrl)

// R-TYPE INSTRUCTIONS
      
        6'b000001: begin // ADD   - Add
            alu_result = data_1 + data_2;
        end

        6'b000010: begin // SUB   - Subtract
            alu_result = data_1 - data_2;
        end

        6'b000011: begin // XOR   - Bitwise Exclusive OR
            alu_result = data_1 ^ data_2;
        end

        6'b000100: begin // OR    - Bitwise OR
            alu_result = data_1 | data_2;
        end

        6'b000101: begin // AND   - Bitwise AND
            alu_result = data_1 & data_2;
        end

        6'b000110: begin // SLL   - Shift Left Logical
            alu_result = data_1 << data_2[4:0];
        end

        6'b000111: begin // SRL   - Shift Right Logical
            alu_result = data_1 >> data_2[4:0];
        end

        6'b001000: begin // SRA   - Shift Right Arithmetic
            alu_result = $signed(data_1) >>> data_2[4:0];
        end

        6'b001001: begin // SLT   - Set Less Than (Signed)
            alu_result = ($signed(data_1) < $signed(data_2)) ? 32'd1 : 32'd0;
        end

        6'b001010: begin // SLTU  - Set Less Than Unsigned
            alu_result = (data_1 < data_2) ? 32'd1 : 32'd0;
        end

        
// I-TYPE INSTRUCTIONS
        
        6'b001011: begin // ADDI  - Add Immediate
            alu_result = data_1 + data_2;
        end

        6'b001100: begin // XORI  - Exclusive OR Immediate
            alu_result = data_1 ^ data_2;
        end

        6'b001101: begin // ORI   - OR Immediate
            alu_result = data_1 | data_2;
        end

        6'b001110: begin // ANDI  - AND Immediate
            alu_result = data_1 & data_2;
        end

        6'b001111: begin // SLLI  - Shift Left Logical Immediate
            alu_result = data_1 << data_2[4:0];
        end

        6'b010000: begin // SRLI  - Shift Right Logical Immediate
            alu_result = data_1 >> data_2[4:0];
        end

        6'b010001: begin // SRAI  - Shift Right Arithmetic Immediate
            alu_result = $signed(data_1) >>> data_2[4:0];
        end

        6'b010010: begin // SLTI  - Set Less Than Immediate (Signed)
            alu_result = ($signed(data_1) < $signed(data_2)) ? 32'd1 : 32'd0;
        end

        6'b010011: begin // SLTIU - Set Less Than Immediate Unsigned
            alu_result = (data_1 < data_2) ? 32'd1 : 32'd0;
        end

  // LOAD INSTRUCTIONS
      
        6'b010100: begin // LB    - Load Byte Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b010101: begin // LH    - Load Half Word Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b010110: begin // LW    - Load Word Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b010111: begin // LBU   - Load Byte Unsigned Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b011000: begin // LHU   - Load Half Word Unsigned Address Calculation
            alu_result = data_1 + data_2;
        end

   // STORE INSTRUCTIONS
           
        6'b011001: begin // SB    - Store Byte Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b011010: begin // SH    - Store Half Word Address Calculation
            alu_result = data_1 + data_2;
        end

        6'b011011: begin // SW    - Store Word Address Calculation
            alu_result = data_1 + data_2;
        end

   // BRANCH INSTRUCTIONS
               
        6'b011100: begin // BEQ   - Branch if Equal
            zero = (data_1 == data_2) ? 1'b1 : 1'b0;
        end

        6'b011101: begin // BNE   - Branch if Not Equal
            zero = (data_1 != data_2) ? 1'b1 : 1'b0;
        end

        6'b011110: begin // BLT   - Branch if Less Than (Signed)
            zero = ($signed(data_1) < $signed(data_2)) ? 1'b1 : 1'b0;
        end

        6'b011111: begin // BGE   - Branch if Greater Than or Equal (Signed)
            zero = ($signed(data_1) >= $signed(data_2)) ? 1'b1 : 1'b0;
        end

        6'b100000: begin // BLTU  - Branch if Less Than Unsigned
            zero = (data_1 < data_2) ? 1'b1 : 1'b0;
        end

        6'b100001: begin // BGEU  - Branch if Greater Than or Equal Unsigned
            zero = (data_1 >= data_2) ? 1'b1 : 1'b0;
        end

    // JALR INSTRUCTION
       
        6'b100010: begin // JALR  - Jump And Link Register Target Calculation
            alu_result = (data_1 + data_2) & 32'hFFFF_FFFE;
        end

    // MUL / DIV OPERATIONS
      
       6'b100011: begin // MUL    - Multiply
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b100100: begin // DIV    - Divide Signed
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b100101: begin // REM    - Remainder Signed
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b100110: begin // REMU   - Remainder Unsigned
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b100111: begin // MULH   - Multiply High Signed × Signed
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b101000: begin // DIVU   - Divide Unsigned
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b101001: begin // MULHSU - Multiply High Signed × Unsigned
            alu_result = 32'b0;
            zero       = 1'b0;
        end

        6'b101010: begin // MULHU  - Multiply High Unsigned × Unsigned
            alu_result = 32'b0;
            zero       = 1'b0;
        end

   // DEFAULT
        
        default: begin
            alu_result = 32'b0;
            zero       = 1'b0;
        end
    endcase
end

endmodule