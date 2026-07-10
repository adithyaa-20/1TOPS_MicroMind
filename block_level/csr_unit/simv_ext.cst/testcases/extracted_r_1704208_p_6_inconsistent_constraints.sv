class c_1704208_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704208_6;
    c_1704208_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xxz111xxzxz01xx1x11z0zxxxx0z0zxxxxxxxxzxxzzzzzzzzxzxxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
