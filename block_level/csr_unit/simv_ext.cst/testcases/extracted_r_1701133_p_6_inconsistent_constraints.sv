class c_1701133_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701133_6;
    c_1701133_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111100z000x1z0xzxx1zz1zx0xx10001xzzxxzzxxxxxxzxzxxzzzzxzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
