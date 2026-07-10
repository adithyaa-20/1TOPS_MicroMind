class c_1703760_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703760_6;
    c_1703760_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0x11xz110z000zxxx0zz0100x0zx0xxzxxxxzzzxxxxzxzxxzxzxzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
