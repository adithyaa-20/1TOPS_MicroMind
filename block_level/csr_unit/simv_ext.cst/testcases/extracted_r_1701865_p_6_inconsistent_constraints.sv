class c_1701865_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701865_6;
    c_1701865_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x00010zx01110zz0z11010000zx0xxzzzxxzxzzxzxxxzzxzxzxzxzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
