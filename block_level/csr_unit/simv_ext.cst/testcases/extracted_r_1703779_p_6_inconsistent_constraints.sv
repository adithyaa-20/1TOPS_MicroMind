class c_1703779_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703779_6;
    c_1703779_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x010zzz1zzx0xzz101xx1z1x00zzx0xzzzxzxzxzxzxzxxzzxzzxzxzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
