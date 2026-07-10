class c_1703140_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703140_6;
    c_1703140_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z0zx0zzzz001z0zz0000xzz0xx0x1zzzzxxxzxxxxxxzzxzzzxxzxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
