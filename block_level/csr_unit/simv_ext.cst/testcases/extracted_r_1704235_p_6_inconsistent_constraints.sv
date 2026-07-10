class c_1704235_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704235_6;
    c_1704235_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz0xx0xx1zzx01zz0z010x0x001xx1zzxzxzxzxxxzzzxxzxzxxzxzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
