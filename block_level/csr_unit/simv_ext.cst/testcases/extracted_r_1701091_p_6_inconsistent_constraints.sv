class c_1701091_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701091_6;
    c_1701091_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz0zxz01xz1zx00000zx0x1x1zxz11zxzxxxxzxzzzxzxzxxzzzxzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
