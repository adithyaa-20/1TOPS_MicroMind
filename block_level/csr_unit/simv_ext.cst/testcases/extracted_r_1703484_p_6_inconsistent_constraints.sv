class c_1703484_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703484_6;
    c_1703484_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zzz0xzz0z0zzzxzz0zzxzx11z0xzzxxxxxxzxxxxxxzxzzzzzxxxxzzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
