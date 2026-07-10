class c_1700927_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700927_6;
    c_1700927_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01100x10x1x0z0x0x1x0z0zxzz0x0x0zzxxzxxzxxxxxxzxxzxxzxxzxzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
