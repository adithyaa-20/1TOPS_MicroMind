class c_1703307_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703307_6;
    c_1703307_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzx00x1zx1zxx0xxxzx01xz1zz01zz0xzxzxxxxzxzzxxzxzzzxxxxxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
