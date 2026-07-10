class c_1704014_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704014_6;
    c_1704014_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx1101zxz1z010xzz00zx101xx0xz10xzxzzxzxxzzxzxxzzxzxxxxzxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
