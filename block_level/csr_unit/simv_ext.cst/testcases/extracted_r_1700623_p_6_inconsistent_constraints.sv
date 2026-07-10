class c_1700623_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700623_6;
    c_1700623_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xz11zz1010111z0z0z1z010xzz0z10zxzzzxzzxzzxzxzzxxxxzxzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
