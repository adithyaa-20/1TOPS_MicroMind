class c_1703968_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703968_6;
    c_1703968_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z01xxxx11xxxx0111xzz1zz01xx0xxxxxxxzxxzzzxxzzzzxzzzzzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
