class c_1703435_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703435_6;
    c_1703435_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz0x1z00zxzz0100xzz1zzz1xz1xz1zxxzxzxzxzzxxzzzxxxxzxxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
