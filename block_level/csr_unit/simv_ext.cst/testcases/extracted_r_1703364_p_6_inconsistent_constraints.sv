class c_1703364_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703364_6;
    c_1703364_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110x00z01xx00xxx1x1xx01x1010100xxzxzxxzxzxxxxzxzxxxzxxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
