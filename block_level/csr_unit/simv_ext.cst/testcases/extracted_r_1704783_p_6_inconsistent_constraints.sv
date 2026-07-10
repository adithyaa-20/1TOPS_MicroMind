class c_1704783_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704783_6;
    c_1704783_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzx10xxz0x10zxx011z11xxz1xzzz0zxzxxxzzxzxzzzxxxzxzzxzzxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
