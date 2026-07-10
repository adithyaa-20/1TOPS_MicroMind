class c_1704824_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704824_6;
    c_1704824_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzx0xz10zxz000x0001zx1z0100zx01zxzzzxxxzxxzxzzzxzzzxzzzxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
