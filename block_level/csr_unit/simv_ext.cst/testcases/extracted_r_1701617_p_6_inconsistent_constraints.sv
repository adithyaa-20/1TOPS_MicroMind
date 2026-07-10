class c_1701617_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701617_6;
    c_1701617_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz010zx0110zz1zzzz0zz11zx1x11xxzxzzxxxzzxxzxxzzxzxzzxzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
