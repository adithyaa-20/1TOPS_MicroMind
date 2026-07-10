class c_1703065_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703065_6;
    c_1703065_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0111zzxz000z0xxzxzz0x1z0x01xzxxxzzzzzzzxxzxzxxxzzxzxxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
