class c_1702859_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702859_6;
    c_1702859_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxxxz1x10x11xxx1100xx01xx0x10zzxxzzzzxzxxxzxzxzxxxxzxxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
