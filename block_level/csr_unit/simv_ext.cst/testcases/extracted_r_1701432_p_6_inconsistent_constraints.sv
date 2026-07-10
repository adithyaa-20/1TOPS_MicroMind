class c_1701432_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701432_6;
    c_1701432_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxxx00z1z011zx011z1xzx11xxz00xxzxxzzzxzzxxzxxzzxxzzzzxzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
