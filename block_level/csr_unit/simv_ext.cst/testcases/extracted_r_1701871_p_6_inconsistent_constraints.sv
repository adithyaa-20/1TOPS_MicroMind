class c_1701871_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701871_6;
    c_1701871_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz110xx10x1xzz0x0x11z0z0x0zzz011xzxxzxzzxxzzxzzzzzzxzxzzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
