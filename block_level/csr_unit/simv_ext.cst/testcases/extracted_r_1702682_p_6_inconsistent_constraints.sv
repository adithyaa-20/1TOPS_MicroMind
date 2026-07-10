class c_1702682_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702682_6;
    c_1702682_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0zz0x00110x11z0zz01x10xx011xxxzxxzzxxzzxzxxxxzxxxxxzxxxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
