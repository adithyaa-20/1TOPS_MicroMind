class c_1701251_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701251_6;
    c_1701251_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z10101xz0z00x0x0x1zz0zzx111z1zzzzzxzzxxzxxzzxxzzxzxxzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
