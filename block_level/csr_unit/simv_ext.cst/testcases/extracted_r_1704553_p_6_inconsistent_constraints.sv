class c_1704553_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704553_6;
    c_1704553_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x00xxx00x0zx01x111010zz1z1100xxxzzzxzxxzzxxxzzzxzzxxxzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
