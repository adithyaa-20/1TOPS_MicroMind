class c_1704870_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704870_6;
    c_1704870_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111xxz0xxzz011z0zx0z0xz0x00z1x1zxxzzzzxxzxzxzzxxxzxxzxzzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
