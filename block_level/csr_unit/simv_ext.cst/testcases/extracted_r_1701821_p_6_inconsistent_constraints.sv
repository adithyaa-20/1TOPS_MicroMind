class c_1701821_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701821_6;
    c_1701821_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zzz0xzzxx000x001x11z0xzz0z100xzxzxzxzxxzxxzzzzzzzxxzzzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
