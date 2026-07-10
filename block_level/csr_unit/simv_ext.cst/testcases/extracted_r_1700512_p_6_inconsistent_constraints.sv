class c_1700512_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700512_6;
    c_1700512_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0x10x101xx0x1110z10z1zxx0zz00zzxxxxxzzxxxzxzzxxxxxzzzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
