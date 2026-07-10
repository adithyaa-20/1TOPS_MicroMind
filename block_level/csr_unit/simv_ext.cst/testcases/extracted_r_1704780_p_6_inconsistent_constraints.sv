class c_1704780_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704780_6;
    c_1704780_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x0x11zz011zx1x10zxzx00xx00z1xzxxxzxxxxxxzxxzzxxzxxxxxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
