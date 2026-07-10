class c_1702276_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702276_6;
    c_1702276_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1x1011z1zzx101x1zzz1110x00x11xxxzxzzxzzxxxzxxzzxxzzxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
