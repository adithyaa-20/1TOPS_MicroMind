class c_1701832_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701832_6;
    c_1701832_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10zxz1x10x1z000zx01xz1xz0100z0xxzzxxzxzzzzxzxzzxzxxxxxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
