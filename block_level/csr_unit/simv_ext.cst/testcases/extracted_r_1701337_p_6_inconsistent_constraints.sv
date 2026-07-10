class c_1701337_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701337_6;
    c_1701337_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001zzxzz10x01zzz0xzxzx1x00zxzzzzzzxxzzxzxxzzzzzxxzzxzxzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
