class c_1703141_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703141_6;
    c_1703141_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzxx00000110x000110z1zxz1z010zzxzzxzzxxxzzxxzxxzxxzzxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
