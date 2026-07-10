class c_1703057_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703057_6;
    c_1703057_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzzz0z0z1z00xx0x0z1z10x0zx01xzzzxzzxzzxxzzzxzxzxzzzxxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
