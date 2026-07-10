class c_1701594_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701594_6;
    c_1701594_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z11zz0zz0x00x1x11zzxzzz10z000xzxxzzxxzxzzxxxxxzxxzxxxzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
