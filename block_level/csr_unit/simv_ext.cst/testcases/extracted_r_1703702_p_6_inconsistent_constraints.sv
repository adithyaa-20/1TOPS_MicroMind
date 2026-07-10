class c_1703702_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703702_6;
    c_1703702_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xxzz1zxx00011xzx1xx01zxzx1110zxzzzzzzzxzxzxxxxxzzzzzzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
