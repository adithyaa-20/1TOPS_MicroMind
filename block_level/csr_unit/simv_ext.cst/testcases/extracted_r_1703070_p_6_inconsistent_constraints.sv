class c_1703070_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703070_6;
    c_1703070_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z011z0011zxzx11xxx0xzz0z11x11x0zzxzxxzzzzzzzzxxxzxzxzzxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
