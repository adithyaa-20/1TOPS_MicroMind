class c_1705030_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705030_6;
    c_1705030_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z00zzz000110z11110z0xx11z1xxxxzxzxxzzzxxzzxxxzzzxxxzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
