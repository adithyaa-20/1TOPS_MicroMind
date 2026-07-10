class c_1701354_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701354_6;
    c_1701354_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11x11x1x1000xzz01zxz0x1xz0x010zzzxxzxzzzxxxzxzxxzzxzxzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
