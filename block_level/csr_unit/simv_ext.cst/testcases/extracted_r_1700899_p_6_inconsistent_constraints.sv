class c_1700899_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700899_6;
    c_1700899_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1000z010100x00xz1z0xzz0111z0000xzxxzxxxxzzzxzxzxzzxxxzxxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
