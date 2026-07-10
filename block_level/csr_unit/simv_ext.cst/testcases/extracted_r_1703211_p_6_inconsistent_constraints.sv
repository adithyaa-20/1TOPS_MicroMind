class c_1703211_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703211_6;
    c_1703211_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xzz010zx011zz10000x1zx10x11z0zxxzzxzzxzzxzxxxxzxzzzxzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
