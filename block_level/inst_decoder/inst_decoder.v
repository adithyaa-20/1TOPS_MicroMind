module inst_decoder(

    input wire [31:0] inst_out,
    input wire stall_id,

    output reg [6:0] op_code,
    output reg [2:0] fn_3,
    output reg [6:0] fn_7,
    output reg [4:0] rs_1,
    output reg [4:0] rs_2,
    output reg [4:0] rd,
    output reg [31:0] imm,
    output reg illegal_inst,
    output reg ecall,
    output reg ebreak,
    output reg csr_enable,
    output reg mret

);

always @(*) begin

    op_code      = 7'b0;   
    fn_3         = 3'b0;
    fn_7         = 7'b0;
    rs_1         = 5'b0;
    rs_2         = 5'b0;
    rd           = 5'b0;
    imm          = 32'b0;
    illegal_inst = 1'b0;
    ecall        = 1'b0;
    ebreak       = 1'b0;
    mret         = 1'b0;
    csr_enable   = 1'b0;

    if (!stall_id) begin

        op_code = inst_out[6:0];

        if (op_code == 7'b0110011) begin
            fn_3 = inst_out[14:12];
            fn_7 = inst_out[31:25];
            rs_1 = inst_out[19:15];
            rs_2 = inst_out[24:20];
            rd   = inst_out[11:7];
        end

        else if (op_code == 7'b0010011 || op_code == 7'b0000011) begin
            fn_3 = inst_out[14:12];
            rs_1 = inst_out[19:15];
            imm  = inst_out[31:20];
            rd   = inst_out[11:7];
        end

        else if (op_code == 7'b0100011) begin
            fn_3 = inst_out[14:12];
            rs_1 = inst_out[19:15];
            imm  = {inst_out[31:25], inst_out[11:7]};
            rs_2 = inst_out[24:20];
        end

        else if (op_code == 7'b1100011) begin
            fn_3 = inst_out[14:12];
            rs_1 = inst_out[19:15];
            imm  = {inst_out[31], inst_out[7], inst_out[30:25], inst_out[11:8]};
            rs_2 = inst_out[24:20];
        end

        else if (op_code == 7'b0110111) begin
            imm = inst_out[31:12];
            rd  = inst_out[11:7];
        end

        else if (op_code == 7'b1101111) begin
            imm = {inst_out[31], inst_out[19:12], inst_out[20], inst_out[30:21]};
            rd  = inst_out[11:7];
        end

        else if (op_code == 7'b1110011) begin
            if (inst_out[31:20] == 12'b000000000000) begin
                ecall = 1'b1;
            end
            else if (inst_out[31:20] == 12'b000000000001) begin
                ebreak = 1'b1;
            end
            else if (inst_out[31:20] == 12'b001100000010) begin
                mret = 1'b1;
            end
            else if (inst_out[14:12] != 3'b000) begin
                csr_enable = 1'b1;
            end
        end

        else begin
            illegal_inst = 1'b1;
        end

    end

end

endmodule
