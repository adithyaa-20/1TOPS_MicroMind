class c_1701678_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701678_6;
    c_1701678_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0x1x10z1xxzz011xzz1x101z1xx01zzxzxxxxzxxzxzxzxxzzzxxzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
