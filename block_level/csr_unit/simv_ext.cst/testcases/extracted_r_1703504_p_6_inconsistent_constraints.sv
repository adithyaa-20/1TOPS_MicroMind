class c_1703504_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703504_6;
    c_1703504_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011010zz11zzzxx011z01x0xx110x0x1zzxzzxzxzxzzzxxzxxzzzzzxzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
