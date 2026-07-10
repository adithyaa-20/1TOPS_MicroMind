class c_1704860_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704860_6;
    c_1704860_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xzxzz1zz0xxxzxx1z0x1z0x100z0xxzxzzxzxzzzxzxzxzxzxzxzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
