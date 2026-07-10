class c_1703241_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703241_6;
    c_1703241_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x001x0z01zz1z0zz1zz0xzzzz0xxx1xxzzzxxzzxxxxxxxzxzxzzzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
