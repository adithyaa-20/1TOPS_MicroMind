class c_1701195_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701195_6;
    c_1701195_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1001z0x10000zx0z0z10z11x1x1zzxzzzzzxxxxzzzzxzxxxxxzxzzxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
