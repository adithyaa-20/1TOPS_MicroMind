class c_1704981_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704981_6;
    c_1704981_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10z0z01xxxzxz00z1zzz0zzx1xzz0z0xzzzxxzxxxxxxxzzzxzxxxxxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
