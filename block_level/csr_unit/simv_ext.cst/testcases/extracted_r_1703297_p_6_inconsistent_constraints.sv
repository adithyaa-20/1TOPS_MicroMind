class c_1703297_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703297_6;
    c_1703297_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx001z0xz0xxzx110zz0zxzz11zxz1xxxxxzzzzxzzxzzzzzxxxzxzzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
