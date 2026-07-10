class c_1703793_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703793_6;
    c_1703793_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x010x0z111xx011z1x0xxx10z0zzx0xxzxzzzzzzzzxxzxxzxxxzzxxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
