class c_1701194_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701194_6;
    c_1701194_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z00110x0z11x1x100x100x0xx0xxz1zxzzzzxzxxxzxxzxxxxzxzxxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
