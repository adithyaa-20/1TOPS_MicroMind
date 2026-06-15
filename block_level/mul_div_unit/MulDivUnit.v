`include "header.vh"

module MulDivUnit (
        input wire clk,
        input wire rst,
        input wire [5:0] alu_ctrl,
        input wire [31:0] rd_1,
        input wire [31:0] rd_2,
        output reg [31:0] md_result,
        output reg md_busy);

        // --- Multiplication signals ---
        wire mul_en;
        reg [63:0] product;
        reg [63:0] product_next;
        reg [63:0] m_reg;
        reg [31:0] q_reg;
        reg mul_active;
        reg negate_mul_result;

        // --- Division signals ---
        wire div_en;
        reg [32:0] remainder;
        reg [31:0] quotient;
        reg [31:0] divisor;
        reg [64:0] shifted_value;
        reg [32:0] temp_remainder;
        reg div_active;
        reg negate_quotient;
        reg negate_remainder;

        // --- Common signals ---
        reg [5:0] count;

        assign mul_en = (alu_ctrl == `ALU_MUL)   ||
                        (alu_ctrl == `ALU_MULU)  ||
                        (alu_ctrl == `ALU_MULSU) ||
                        (alu_ctrl == `ALU_MULH);

        assign div_en = (alu_ctrl == `ALU_DIV)   ||
                        (alu_ctrl == `ALU_DIVU)  ||
                        (alu_ctrl == `ALU_REM)   ||
                        (alu_ctrl == `ALU_REMU);

        always@(posedge clk or posedge rst)
        begin
                if (rst)
                begin
                        // clear all registers
                        md_result         <= 32'd0;
                        product           <= 64'd0;
                        product_next      <= 64'd0;
                        m_reg             <= 64'd0;
                        q_reg             <= 32'd0;
                        negate_mul_result <= 1'b0;
                        remainder         <= 33'd0;
                        quotient          <= 32'd0;
                        divisor           <= 32'd0;
                        temp_remainder    <= 33'd0;
                        shifted_value     <= 65'd0;
                        negate_quotient   <= 1'b0;
                        negate_remainder  <= 1'b0;
                        count             <= 6'd0;
                        md_busy           <= 1'b0;
                        mul_active        <= 1'b0;
                        div_active        <= 1'b0;
                end

                else
                begin

                        // -------------------------------------------------------
                        // MULTIPLICATION LOAD
                        // -------------------------------------------------------
                        if (mul_en == 1'b1 && md_busy == 1'b0)
                        begin
                                // rd_1 — convert to +ve if signed op and rd_1 is -ve
                                if ((alu_ctrl == `ALU_MULH || alu_ctrl == `ALU_MULSU) && rd_1[31])
                                        m_reg <= {32'd0, (~rd_1 + 1)};
                                else
                                        m_reg <= {32'd0, rd_1};

                                // rd_2 — convert to +ve if signed op and rd_2 is -ve
                                if ((alu_ctrl == `ALU_MULH) && rd_2[31])
                                        q_reg <= (~rd_2 + 1);
                                else
                                        q_reg <= rd_2;

                                // set negate flag — decides if result needs sign flip after loop
                                if (alu_ctrl == `ALU_MULH)
                                        negate_mul_result <= rd_1[31] ^ rd_2[31]; // -ve if signs differ
                                else if (alu_ctrl == `ALU_MULSU)
                                        negate_mul_result <= rd_1[31];            // -ve if rd_1 is -ve
                                else
                                        negate_mul_result <= 1'b0;                // unsigned, always +ve

                                count        <= 6'd0;
                                product      <= 64'd0;
                                product_next <= 64'd0;
                                md_busy      <= 1'b1;
                                mul_active   <= 1'b1;
                                div_active   <= 1'b0;
                        end

                        // -------------------------------------------------------
                        // DIVISION LOAD
                        // -------------------------------------------------------
                        else if (div_en == 1'b1 && md_busy == 1'b0)
                        begin
                                if (rd_2 == 32'd0)
                                begin
                                        // div by zero — fixed results per RISC-V spec
                                        md_busy    <= 1'b0;
                                        mul_active <= 1'b0;
                                        div_active <= 1'b0;

                                        case(alu_ctrl)
                                                `ALU_DIV:  md_result <= 32'hFFFFFFFF; // -1
                                                `ALU_DIVU: md_result <= 32'hFFFFFFFF; // max unsigned
                                                `ALU_REM:  md_result <= rd_1;         // dividend unchanged
                                                `ALU_REMU: md_result <= rd_1;         // dividend unchanged
                                                default:   md_result <= 32'd0;
                                        endcase
                                end

                                else
                                begin
                                        // rd_1 — convert to +ve if signed op and rd_1 is -ve
                                        if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) && rd_1[31])
                                                quotient <= (~rd_1 + 1);
                                        else
                                                quotient <= rd_1;

                                        // rd_2 — convert to +ve if signed op and rd_2 is -ve
                                        if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) && rd_2[31])
                                                divisor <= (~rd_2 + 1);
                                        else
                                                divisor <= rd_2;

                                        // quotient is -ve if rd_1 and rd_2 have opposite signs
                                        negate_quotient  <= (alu_ctrl == `ALU_DIV) && (rd_1[31] ^ rd_2[31]);

                                        // remainder takes the sign of rd_1 (dividend)
                                        negate_remainder <= (alu_ctrl == `ALU_REM) && rd_1[31];

                                        remainder  <= 33'd0;
                                        count      <= 6'd0;
                                        md_busy    <= 1'b1;
                                        div_active <= 1'b1;
                                        mul_active <= 1'b0;
                                end
                        end

                        // -------------------------------------------------------
                        // EXECUTION (busy loop)
                        // -------------------------------------------------------
                        else if (md_busy == 1'b1)
                        begin

                                // --- Multiplication loop (shift and add) ---
                                if (mul_active == 1'b1)
                                begin
                                        // if q_reg LSB=1 add m_reg, else hold product
                                        product_next <= product;
                                        if (q_reg[0] == 1'b1)
                                                product_next <= product + m_reg;

                                        product <= product_next; // latch prev cycle result
                                        m_reg   <= m_reg << 1;   // shift left each cycle
                                        q_reg   <= q_reg >> 1;   // shift out processed bit
                                        count   <= count + 1;

                                        if (count == 6'd32)
                                        begin
                                                md_busy    <= 1'b0;
                                                mul_active <= 1'b0;

                                                // write final result based on operation
                                                case(alu_ctrl)

                                                        `ALU_MUL:
                                                        begin
                                                                // lower 32 bits, unsigned — no sign flip
                                                                md_result <= product_next[31:0];
                                                        end

                                                        `ALU_MULU:
                                                        begin
                                                                // upper 32 bits, unsigned — no sign flip
                                                                md_result <= product_next[63:32];
                                                        end

                                                        `ALU_MULSU:
                                                        begin
                                                                // upper 32 bits — flip sign if rd_1 was -ve
                                                                if (negate_mul_result)
                                                                        md_result <= ~product_next[63:32] + 1;
                                                                else
                                                                        md_result <= product_next[63:32];
                                                        end

                                                        `ALU_MULH:
                                                        begin
                                                                // upper 32 bits — flip sign if rd_1 and rd_2 had opposite signs
                                                                if (negate_mul_result)
                                                                        md_result <= ~product_next[63:32] + 1;
                                                                else
                                                                        md_result <= product_next[63:32];
                                                        end

                                                        default:
                                                                md_result <= 32'd0;
                                                endcase
                                        end
                                end

                                // --- Division loop (non-restoring shift) ---
                                else if (div_active == 1'b1)
                                begin
                                        // shift {remainder,quotient} left to bring next dividend bit in
                                        shifted_value  <= {remainder, quotient} << 1;

                                        // subtract divisor; bit[32]=1 means borrow (remainder < divisor)
                                        temp_remainder <= shifted_value[64:32] - {1'b0, divisor};

                                        if (temp_remainder[32] == 1'b1)
                                        begin
                                                // borrow — restore remainder, quotient bit = 0
                                                remainder <= shifted_value[64:32];
                                                quotient  <= {shifted_value[31:1], 1'b0};
                                        end
                                        else
                                        begin
                                                // no borrow — keep subtracted remainder, quotient bit = 1
                                                remainder <= temp_remainder;
                                                quotient  <= {shifted_value[31:1], 1'b1};
                                        end

                                        count <= count + 1;

                                        if (count == 6'd32)
                                        begin
                                                md_busy    <= 1'b0;
                                                div_active <= 1'b0;

                                                // write final result based on operation
                                                case(alu_ctrl)

                                                        `ALU_DIV:
                                                        begin
                                                                // flip sign if rd_1 and rd_2 had opposite signs
                                                                if (negate_quotient)
                                                                        md_result <= ~quotient + 1;
                                                                else
                                                                        md_result <= quotient;
                                                        end

                                                        `ALU_DIVU:
                                                        begin
                                                                // unsigned — no sign flip
                                                                md_result <= quotient;
                                                        end

                                                        `ALU_REM:
                                                        begin
                                                                // flip sign if rd_1 (dividend) was -ve
                                                                if (negate_remainder)
                                                                        md_result <= ~remainder[31:0] + 1;
                                                                else
                                                                        md_result <= remainder[31:0];
                                                        end

                                                        `ALU_REMU:
                                                        begin
                                                                // unsigned — no sign flip
                                                                md_result <= remainder[31:0];
                                                        end

                                                        default:
                                                                md_result <= 32'd0;
                                                endcase
                                        end
                                end

                        end
                end
        end

endmodule
