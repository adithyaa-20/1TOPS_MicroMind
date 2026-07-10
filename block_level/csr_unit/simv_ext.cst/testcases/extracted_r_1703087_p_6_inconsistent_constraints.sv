class c_1703087_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703087_6;
    c_1703087_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzxz0z10110x1zzx0001xzx1zz010zzzzxxzzzxzxzzzxzxzxzxzxzxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
