class c_1704616_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704616_6;
    c_1704616_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz0x0x1z11zzzx10z0z01xz10zz10zxxxxxzxzzxzzzxzxxxxxzxzzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
