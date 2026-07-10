class c_1704926_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704926_6;
    c_1704926_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0x00zz0z0111zxx0z001100zz01zzxzxzxxzzzzxzxxzzxxzxzxzxzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
