class c_1702487_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702487_6;
    c_1702487_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zzx1x0100z0z0x1zzx01xzzz1x101zzxzxzzzxzzxzzzxxxzzxzxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
