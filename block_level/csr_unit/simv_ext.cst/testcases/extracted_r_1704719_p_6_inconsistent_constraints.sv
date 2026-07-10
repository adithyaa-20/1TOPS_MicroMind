class c_1704719_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704719_6;
    c_1704719_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110x0z1zxxzx00zx1zzz0xzz01x0000zzxxxxxzxzzxxzxxxzzxzzxxxxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
