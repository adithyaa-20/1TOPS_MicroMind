class c_1704582_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704582_6;
    c_1704582_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1z1z0x1z0xx00x110xxzx10zxx1zzzzxxxxxxzzzzzzxxxxzzzxxxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
