class c_1700068_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700068_6;
    c_1700068_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z0z0z11z10x00xz1x0x0z0100x1x1xxxzzxzzzxxzzxxxxxzzzzzxzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
