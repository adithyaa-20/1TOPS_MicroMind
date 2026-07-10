class c_1703567_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703567_6;
    c_1703567_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x001zxxzz10xx0z0xzz01x0zzzzxxxxzxzzzxzxzxxzxxzzxzxzzzxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
