class c_1700845_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700845_6;
    c_1700845_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00xzz010x0zzz0xx11x0x101xxxx1x0zzzzzxxxzxxzxzzzxzzzzxxxzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
