class c_1700383_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700383_6;
    c_1700383_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz10111zz01x1z00z01zx001xx1xx10zxzxxzzxxzxzxzxzzzzzzxxzzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
