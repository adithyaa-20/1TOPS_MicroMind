class c_1703710_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703710_6;
    c_1703710_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzx0zxxxx10001x10z1100x1x11zx1zxxxxxxxzxzxxxxzxzxxzzxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
