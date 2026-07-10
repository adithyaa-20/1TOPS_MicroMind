class c_1700645_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700645_6;
    c_1700645_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz111xzz0x0xzzz000x0xz0xxzz10zzzzxzxxzzzzxzzzxxxxxxzzzzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
