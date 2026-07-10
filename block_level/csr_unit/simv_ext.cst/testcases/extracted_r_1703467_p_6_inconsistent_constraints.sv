class c_1703467_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703467_6;
    c_1703467_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10z110x11zx0x100xzxz0x01zxx001zzxxzxxzxxxzxzxzxzxxzxxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
