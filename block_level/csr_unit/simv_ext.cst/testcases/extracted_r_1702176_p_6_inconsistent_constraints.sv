class c_1702176_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702176_6;
    c_1702176_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zzxxxzx0z0z0xzz10010x1x0111x1zxzzxzzzzxzxzxxzzxxxxxzzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
