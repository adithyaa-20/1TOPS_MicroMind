class c_1701551_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701551_6;
    c_1701551_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11010010x00zx00zzz0x000x11zx0xzxxzzxzzzxzzzzzzzxxzxxzxzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
