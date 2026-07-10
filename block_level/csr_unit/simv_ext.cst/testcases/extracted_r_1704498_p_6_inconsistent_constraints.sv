class c_1704498_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704498_6;
    c_1704498_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xz01zx0xx0x1x011x11xx0xxz00z1zxxzzxzxxzzzzzxxzzzxxxxxxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
