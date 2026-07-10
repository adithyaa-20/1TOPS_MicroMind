class c_1703672_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703672_6;
    c_1703672_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zxz0x1x101x0101101xz001z1xx0xxxzzzxzzzzzzzxxzxzxxzzxzxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
