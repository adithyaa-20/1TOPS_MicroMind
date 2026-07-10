class c_1703693_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703693_6;
    c_1703693_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzx010x11x1xx110z0zz1xx1z0z1zz0zxzxxxxzxzxxxzzxzxzxxxzxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
