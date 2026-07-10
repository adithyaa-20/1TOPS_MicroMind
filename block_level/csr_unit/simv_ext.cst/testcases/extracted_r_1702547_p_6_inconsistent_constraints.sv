class c_1702547_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702547_6;
    c_1702547_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxzxzzxx0z11zx1z000z01x1xz0x01zxzxxxxxzxxzxzzxzxxxxxzxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
