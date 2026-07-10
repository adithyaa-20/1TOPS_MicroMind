class c_1703892_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703892_6;
    c_1703892_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zzzz0x1x10x00zxzxz0x1x0x10z0zzxzxxxzzxzzxzxxxzzzxxzzzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
