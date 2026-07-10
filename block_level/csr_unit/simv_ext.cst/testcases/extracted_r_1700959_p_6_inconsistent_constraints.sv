class c_1700959_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700959_6;
    c_1700959_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001zzz1z0111zxz0xzx0x0z01xxz1x1xxxzxxxzzxzxxzzxxxxxzxzxzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
