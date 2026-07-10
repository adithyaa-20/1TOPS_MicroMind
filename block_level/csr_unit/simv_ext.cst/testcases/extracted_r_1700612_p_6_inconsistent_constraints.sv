class c_1700612_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700612_6;
    c_1700612_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0xz001z0x001x00xz11x11xxz1xz1zzzxzzzxxxxxxxzzzzzzzzxxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
