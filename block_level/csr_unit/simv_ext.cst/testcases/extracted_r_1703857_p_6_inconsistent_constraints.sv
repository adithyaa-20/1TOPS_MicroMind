class c_1703857_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703857_6;
    c_1703857_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz0x010z011x1z1x100000011xzxz01zzzxxxzzzxxzzxzxxxxzxxzzxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
