class c_1704359_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704359_6;
    c_1704359_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011x01zxz0x100zxzzx1101011z0111xxxxxxxzxzxzxzxxzxxxxzzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
