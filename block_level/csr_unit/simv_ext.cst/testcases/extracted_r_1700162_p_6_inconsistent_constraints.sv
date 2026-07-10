class c_1700162_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700162_6;
    c_1700162_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0zxz10xzx10x1z1z0x11110xzx1xxzzzxzzzzzxxzxxxxzxzzxxxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
