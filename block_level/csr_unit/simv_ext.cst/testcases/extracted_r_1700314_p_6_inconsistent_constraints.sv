class c_1700314_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700314_6;
    c_1700314_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x11x000z110xxx00x1z00xxx11100zzxxxzxxxxzxzzxxzxzzzxzxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
