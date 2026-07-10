class c_1704708_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704708_6;
    c_1704708_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zx100x1x10zx0x0x1xzxzx11z0000xxzzzxzzzxzzzxzzxxxzzxxxzzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
