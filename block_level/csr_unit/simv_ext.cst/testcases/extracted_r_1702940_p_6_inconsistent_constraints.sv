class c_1702940_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702940_6;
    c_1702940_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz1z0001zxzx1x0x0xxz0zxx00x00xzxzzxzxzzzxzxzxxxxzxxxzzzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
