class c_1702256_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702256_6;
    c_1702256_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1x0xzzz10x10x1x1x0xxzx1010zx1xzzxzxxxzzzzzzxxzzzzxxzzxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
