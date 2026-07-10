class c_1704729_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704729_6;
    c_1704729_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z110zz11xxz1zzx10z0x1z101zzxzxxxxxxzxxzxzzzxxzzxxzzxzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
