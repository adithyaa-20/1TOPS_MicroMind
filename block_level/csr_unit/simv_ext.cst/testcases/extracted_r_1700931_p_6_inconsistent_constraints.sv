class c_1700931_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700931_6;
    c_1700931_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zzxx0x000zxz11zz00zz0xx0z1111xxzzxzxzxzzzxzzzzzzzxxzxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
