class c_1702124_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702124_6;
    c_1702124_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z110x01zz10x10zzxz10zzzx00xzz0xxzxxzzxxxzzzzzxzzxzxzxxzzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
