class c_1703461_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703461_6;
    c_1703461_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1z1xx1z0z011z1z1x010zz0x1x10z1zzxxxzzzzzxxxzzzzxzxxzzxxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
