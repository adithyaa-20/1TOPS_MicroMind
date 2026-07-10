class c_1703356_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703356_6;
    c_1703356_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z0xxx0xx0xz1xz0z10zzzxz1xzx0zzzzxxzzxzxzxzzzxxzzxzzxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
