class c_1703947_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703947_6;
    c_1703947_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x0x0z110z111zx1x1zx11xxz01000xxxxxzxxzxzzzxzzxzxzxxxzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
