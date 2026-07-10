class c_1701559_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701559_6;
    c_1701559_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z01zzxx1z000zz0x1zzzx1x0z0x0zxzzxzzxzxzzxzxxxxxzzzxxxzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
