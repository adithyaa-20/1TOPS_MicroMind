class c_1701233_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701233_6;
    c_1701233_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110101xz101x0zz00zzzz0x000zx1x1zxzxxzzzzxxxxxxzzxxzzxzxxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
