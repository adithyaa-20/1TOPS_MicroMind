class c_1700708_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700708_6;
    c_1700708_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011000zz1xx1zxz0zz0x1xxz110z1x1xzzzxxzxxzzzxzzzxzxxxxxzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
