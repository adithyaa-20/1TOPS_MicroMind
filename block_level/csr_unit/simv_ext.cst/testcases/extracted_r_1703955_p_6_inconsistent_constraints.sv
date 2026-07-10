class c_1703955_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703955_6;
    c_1703955_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z101zzzz1z1z0x0xx00xz0xzz0100zxxzzxxxzzxxxxxxxzxzxxzzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
