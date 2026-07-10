class c_1701478_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701478_6;
    c_1701478_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx11zzz111x001z1x0xxx01zxxz01xxzzzxzxzxzzzxzzxzxxxzzxzzxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
