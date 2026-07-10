class c_1703219_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703219_6;
    c_1703219_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111zx0z0x001zxxxz11zzz00z1zz0x1xxxxzxxzxzxxzxxzxzzzzxzxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
