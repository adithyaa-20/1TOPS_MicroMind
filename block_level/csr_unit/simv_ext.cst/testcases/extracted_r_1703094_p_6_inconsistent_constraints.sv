class c_1703094_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703094_6;
    c_1703094_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0z00010z0011z11zzx1xz0x011x01xxxzxzxzzzxzzxzxxxxxzzzxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
