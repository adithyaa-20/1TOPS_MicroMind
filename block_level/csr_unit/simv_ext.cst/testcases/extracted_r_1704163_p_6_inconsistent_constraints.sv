class c_1704163_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704163_6;
    c_1704163_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x001xxzxx0zx0001x1z1z10011z0zzzzxzxzzxzxxzxzzxzxxzzzzzzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
