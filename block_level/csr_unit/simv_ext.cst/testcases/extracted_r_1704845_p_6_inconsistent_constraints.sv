class c_1704845_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704845_6;
    c_1704845_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zzz100xx0x10110x01zz11z0xxx0xxzxxxzzxzzxzzzxxzxxzzxxzzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
