class c_1704341_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704341_6;
    c_1704341_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z11xx0xx0zx01xxx000zzz0zzxx0xxzxxxxxzxzxzxzxzzxzzzxxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
