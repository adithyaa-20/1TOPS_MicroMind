class c_1701315_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701315_6;
    c_1701315_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11100z0xx0xxzz11x11zxx1100xz1zxzxzxxzxxzxxxzxzxxzxxzxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
