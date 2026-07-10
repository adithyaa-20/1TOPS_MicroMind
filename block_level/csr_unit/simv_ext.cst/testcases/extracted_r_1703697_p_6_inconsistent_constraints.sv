class c_1703697_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703697_6;
    c_1703697_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0xxzx1xx1zz000zzxx0001x10x10xzzzxzzzxzzxxzzxxxxxzzzzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
