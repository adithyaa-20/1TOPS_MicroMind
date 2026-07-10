class c_1704701_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704701_6;
    c_1704701_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xx10z10zzz10z0xzzzz100zz11000zzxxxzxxzxzxxxxzxzxxzzzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
