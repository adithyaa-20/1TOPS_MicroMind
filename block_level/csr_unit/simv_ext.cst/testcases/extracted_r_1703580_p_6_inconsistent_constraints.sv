class c_1703580_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703580_6;
    c_1703580_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1x10x10x1xx1z1111xxz1zzz1x1xzzxxzzxxzxxzzxxzxxxxzxxzzxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
