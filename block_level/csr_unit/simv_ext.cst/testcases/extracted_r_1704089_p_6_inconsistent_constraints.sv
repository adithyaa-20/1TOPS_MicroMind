class c_1704089_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704089_6;
    c_1704089_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0z0x1x1x1xzz0zxzx0x0z10x0zz10xzzzxxzzzzxxxxzzzzzzxzxxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
