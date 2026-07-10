class c_1702048_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702048_6;
    c_1702048_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzxx1z0xx1000xxx1zzz0x1110x1zx0xxxxzzxzxxxxzxzzzxxxzzzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
