class c_1700567_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700567_6;
    c_1700567_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0xx0xzx100z0z0zzz0101zx1zz0xzxzzxzxxzxxzzzxzzzxxxxxzzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
