class c_1703797_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703797_6;
    c_1703797_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11zz1010101z10111zzzzz10x0z111zxxzxxzxzxxzxzzxxzzxzzzzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
