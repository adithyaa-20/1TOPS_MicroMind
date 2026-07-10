class c_1702347_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702347_6;
    c_1702347_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1x0001xxzx11zz01x00zz00z1xxz0xxzxzxzzxzxzxxzzzzxxzxzxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
