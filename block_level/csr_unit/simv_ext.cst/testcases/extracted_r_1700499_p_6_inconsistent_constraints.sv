class c_1700499_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700499_6;
    c_1700499_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0xzz0x0xx1z11xzx0x101z00x000zzxxzxzzxxzxzzxzxzxzxzzxzzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
