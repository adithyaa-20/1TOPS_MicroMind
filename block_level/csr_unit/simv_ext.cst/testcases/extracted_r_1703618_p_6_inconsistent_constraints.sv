class c_1703618_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703618_6;
    c_1703618_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx1zz1x11xx1xz010zz1x10110zx11zzxxzxzzzzxzxxzxxxzxxzzzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
