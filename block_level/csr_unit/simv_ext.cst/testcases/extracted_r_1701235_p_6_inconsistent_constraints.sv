class c_1701235_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701235_6;
    c_1701235_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzz010000010zzzzz0z1zx1xzxzx10xxxzxzzzzxzzzxxzxxzxxzzxzzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
