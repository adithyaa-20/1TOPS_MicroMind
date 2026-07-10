class c_1703616_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703616_6;
    c_1703616_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10011xxzz1zzz10zz11x010xzx00z0zzxxzxzzxzzxxxxzxzzxxzzzxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
