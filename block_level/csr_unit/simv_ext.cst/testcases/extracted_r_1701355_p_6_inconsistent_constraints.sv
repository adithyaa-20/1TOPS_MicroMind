class c_1701355_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701355_6;
    c_1701355_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110x11xx10z00zz11x0zxzxxxz10100zzxzzxzxzzzzxxzxxxxxxxxxxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
