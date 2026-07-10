class c_1701404_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701404_6;
    c_1701404_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzzz11xx0z000x011z01xxz10zx00xzzxzxxxzzxzzzxxxxxzxzzzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
