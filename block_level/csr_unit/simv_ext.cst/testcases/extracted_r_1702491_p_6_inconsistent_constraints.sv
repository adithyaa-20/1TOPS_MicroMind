class c_1702491_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702491_6;
    c_1702491_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00010zx0xz0x1zzz10x1zzxxx0x1z1x1zzxxxzxxxzzxxxxzzxzzzxzzxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
