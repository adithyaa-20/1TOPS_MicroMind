class c_1700555_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700555_6;
    c_1700555_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxzx1z0x10z00zzx0zx0010x00zzx10xxxxzxxxxzzzzxxxxxzxxzzxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
