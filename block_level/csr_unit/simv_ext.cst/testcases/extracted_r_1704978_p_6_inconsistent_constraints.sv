class c_1704978_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704978_6;
    c_1704978_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz1xzxz0xxx01xxzz10zx00z0x00xz1zzxxzxzzzzxzxxzxzzxxzzxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
