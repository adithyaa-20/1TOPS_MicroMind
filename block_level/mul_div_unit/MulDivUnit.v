`include "header.vh"

module MulDivUnit (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [5:0]  alu_ctrl,
    input  wire [31:0] rd_1,
    input  wire [31:0] rd_2,
    output reg  [31:0] md_result,
    output reg         md_busy
);

    // ============================================================
    // MULTIPLICATION SIGNALS
    // ============================================================

    wire mul_en;

    reg  [63:0] product;
    wire [63:0] product_next;
    wire [63:0] neg_product_next;
    reg  [63:0] m_reg;
    reg  [31:0] q_reg;

    reg  mul_active;
    reg  negate_mul_result;

    // ============================================================
    // DIVISION SIGNALS
    // ============================================================

    wire div_en;

    reg  [32:0] remainder;
    reg  [31:0] quotient;
    reg  [31:0] divisor;

    wire [64:0] shifted_value;
    wire [32:0] temp_remainder;
    wire [31:0] quotient_next;

    reg  div_active;

    reg  negate_quotient;
    reg  negate_remainder;

    // ============================================================
    // COMMON SIGNALS
    // ============================================================

    reg [5:0] count;

    // ============================================================
    // OPERATION ENABLE
    // ============================================================

    assign mul_en =
            (alu_ctrl == `ALU_MUL)   ||
            (alu_ctrl == `ALU_MULU)  ||
            (alu_ctrl == `ALU_MULSU) ||
            (alu_ctrl == `ALU_MULH);

    assign div_en =
            (alu_ctrl == `ALU_DIV)  ||
            (alu_ctrl == `ALU_DIVU) ||
            (alu_ctrl == `ALU_REM)  ||
            (alu_ctrl == `ALU_REMU);

    // ============================================================
    // MULTIPLICATION COMBINATORIAL PATHS
    // ============================================================

    assign product_next     = (q_reg[0]) ? (product + m_reg) : product;
    assign neg_product_next = ~product_next + 1'b1;

    // ============================================================
    // DIVISION COMBINATORIAL PATHS
    // ============================================================

    assign shifted_value  = {remainder, quotient} << 1;
    assign temp_remainder = shifted_value[64:32] - {1'b0, divisor};

    assign quotient_next  =
            temp_remainder[32] ?
            {shifted_value[31:1], 1'b0} :
            {shifted_value[31:1], 1'b1};

    // ============================================================
    // MAIN SEQUENTIAL BLOCK
    // ============================================================

    always @(posedge clk or posedge rst_n)
    begin

        if (rst_n)
        begin
            md_result           <= 32'd0;
            md_busy             <= 1'b0;

            product             <= 64'd0;

            m_reg               <= 64'd0;
            q_reg               <= 32'd0;

            remainder           <= 33'd0;
            quotient            <= 32'd0;
            divisor             <= 32'd0;

            count               <= 6'd0;

            mul_active          <= 1'b0;
            div_active          <= 1'b0;

            negate_mul_result   <= 1'b0;
            negate_quotient     <= 1'b0;
            negate_remainder    <= 1'b0;
        end

        else
        begin

            // ====================================================
            // MULTIPLICATION LOAD
            // ====================================================

            if (mul_en && !md_busy)
            begin

                // rs1 handling

                if ((alu_ctrl == `ALU_MUL  ||
                     alu_ctrl == `ALU_MULH ||
                     alu_ctrl == `ALU_MULSU) && rd_1[31])

                    m_reg <= {32'd0, (~rd_1 + 1'b1)};

                else
                    m_reg <= {32'd0, rd_1};

                // rs2 handling

                if ((alu_ctrl == `ALU_MUL ||
                     alu_ctrl == `ALU_MULH) && rd_2[31])

                    q_reg <= (~rd_2 + 1'b1);

                else
                    q_reg <= rd_2;

                // sign correction flag

                if (alu_ctrl == `ALU_MUL ||
                    alu_ctrl == `ALU_MULH)

                    negate_mul_result <= rd_1[31] ^ rd_2[31];

                else if (alu_ctrl == `ALU_MULSU)

                    negate_mul_result <= rd_1[31];

                else
                    negate_mul_result <= 1'b0;

                product       <= 64'd0;

                count         <= 6'd0;

                md_busy       <= 1'b1;

                mul_active    <= 1'b1;
                div_active    <= 1'b0;
            end

            // ====================================================
            // DIVISION LOAD
            // ====================================================

            else if (div_en && !md_busy)
            begin

                // divide by zero

                if (rd_2 == 32'd0)
                begin
                    md_busy    <= 1'b0;
                    mul_active <= 1'b0;
                    div_active <= 1'b0;

                    case (alu_ctrl)
                        `ALU_DIV  : md_result <= 32'hFFFFFFFF;
                        `ALU_DIVU : md_result <= 32'hFFFFFFFF;
                        `ALU_REM  : md_result <= rd_1;
                        `ALU_REMU : md_result <= rd_1;
                        default   : md_result <= 32'd0;
                    endcase
                end

                // signed overflow — INT_MIN / -1

                else if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                         (rd_1 == 32'h80000000) &&
                         (rd_2 == 32'hFFFFFFFF))
                begin
                    md_busy    <= 1'b0;
                    mul_active <= 1'b0;
                    div_active <= 1'b0;

                    case (alu_ctrl)
                        `ALU_DIV : md_result <= 32'h80000000;
                        `ALU_REM : md_result <= 32'd0;
                        default  : md_result <= 32'd0;
                    endcase
                end

                // normal division

                else
                begin

                    // dividend handling (absolute value for signed ops)

                    if ((alu_ctrl == `ALU_DIV ||
                         alu_ctrl == `ALU_REM) && rd_1[31])

                        quotient <= (~rd_1 + 1'b1);

                    else
                        quotient <= rd_1;

                    // divisor handling (absolute value for signed ops)

                    if ((alu_ctrl == `ALU_DIV ||
                         alu_ctrl == `ALU_REM) && rd_2[31])

                        divisor <= (~rd_2 + 1'b1);

                    else
                        divisor <= rd_2;

                    // sign flags

                    negate_quotient <=
                            (alu_ctrl == `ALU_DIV) &&
                            (rd_1[31] ^ rd_2[31]);

                    negate_remainder <=
                            (alu_ctrl == `ALU_REM) &&
                            rd_1[31];

                    remainder <= 33'd0;

                    count <= 6'd0;

                    md_busy    <= 1'b1;
                    div_active <= 1'b1;
                    mul_active <= 1'b0;
                end
            end

            // ====================================================
            // EXECUTION
            // ====================================================

            else if (md_busy)
            begin

                // =================================================
                // MULTIPLICATION EXECUTION
                // =================================================

                if (mul_active)
                begin
                    product <= product_next;

                    m_reg <= m_reg << 1;
                    q_reg <= q_reg >> 1;

                    count <= count + 1'b1;

                    if (count == 6'd31)
                    begin
                        md_busy    <= 1'b0;
                        mul_active <= 1'b0;

                        case (alu_ctrl)

                            `ALU_MUL:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[31:0];
                                else
                                    md_result <= product_next[31:0];
                            end

                            `ALU_MULU:
                            begin
                                md_result <= product_next[63:32];
                            end

                            `ALU_MULSU:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[63:32];
                                else
                                    md_result <= product_next[63:32];
                            end

                            `ALU_MULH:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[63:32];
                                else
                                    md_result <= product_next[63:32];
                            end

                            default:
                                md_result <= 32'd0;

                        endcase
                    end
                end

                // =================================================
                // DIVISION EXECUTION
                // =================================================

                else if (div_active)
                begin

                    if (count == 6'd31)
                    begin
                        md_busy    <= 1'b0;
                        div_active <= 1'b0;

                        quotient  <= quotient_next;

                        if (temp_remainder[32])
                            remainder <= shifted_value[64:32];
                        else
                            remainder <= temp_remainder;

                        case (alu_ctrl)

                            `ALU_DIV:
                            begin
                                if (negate_quotient)
                                    md_result <= ~quotient_next + 1'b1;
                                else
                                    md_result <= quotient_next;
                            end

                            `ALU_DIVU:
                            begin
                                md_result <= quotient_next;
                            end

                            `ALU_REM:
                            begin
                                if (negate_remainder)
                                begin
                                    if (temp_remainder[32])
                                        md_result <= ~shifted_value[63:32] + 1'b1;
                                    else
                                        md_result <= ~temp_remainder[31:0] + 1'b1;
                                end
                                else
                                begin
                                    if (temp_remainder[32])
                                        md_result <= shifted_value[63:32];
                                    else
                                        md_result <= temp_remainder[31:0];
                                end
                            end

                            `ALU_REMU:
                            begin
                                if (temp_remainder[32])
                                    md_result <= shifted_value[63:32];
                                else
                                    md_result <= temp_remainder[31:0];
                            end

                            default:
                                md_result <= 32'd0;

                        endcase
                    end

                    else
                    begin
                        remainder <= temp_remainder[32] ?
                                     shifted_value[64:32] :
                                     temp_remainder;

                        quotient  <= quotient_next;

                        count <= count + 1'b1;
                    end
                end
            end
        end
    end

endmodule
