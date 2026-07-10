class c_1700128_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700128_6;
    c_1700128_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz1xx0x100z1z1x1z1x1zzx110100xzxzxxzzzxzxxzzzxxzxxxxzxxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
