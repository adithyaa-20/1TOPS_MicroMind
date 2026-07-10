class c_1701096_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701096_6;
    c_1701096_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1x0x1x0xxzz101xx1x1x0xx10z10xzzxzxxzxxzxzzxzzzxzzxxxxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
