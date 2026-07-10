class c_1700361_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700361_6;
    c_1700361_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz1zxx1zz1zxx0xxzxxx0xz1z1z01zzxxzzxzzxxzxxzxxxxzzzxxzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
