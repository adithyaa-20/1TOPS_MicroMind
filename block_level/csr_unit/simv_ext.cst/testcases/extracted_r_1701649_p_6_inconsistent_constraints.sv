class c_1701649_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701649_6;
    c_1701649_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00100zz01x1zx10xz101zzxxx1xx1x0xxxzxzxzxxxzzxzxxxxzzxzxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
