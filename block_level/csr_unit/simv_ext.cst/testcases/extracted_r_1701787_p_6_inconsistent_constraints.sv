class c_1701787_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701787_6;
    c_1701787_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0100x1x1z1100001zx011zxzz11xxzxxzzxzxxxzxxxzzxzzzzzxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
