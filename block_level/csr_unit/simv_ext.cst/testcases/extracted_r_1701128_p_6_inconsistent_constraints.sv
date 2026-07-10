class c_1701128_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701128_6;
    c_1701128_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x101xx0101000x00011z100zz0z1xxxzxzxxzxzzzxzzxzxzxxzzzxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
