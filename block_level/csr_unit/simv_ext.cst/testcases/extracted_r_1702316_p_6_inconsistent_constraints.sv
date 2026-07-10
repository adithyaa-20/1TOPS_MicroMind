class c_1702316_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702316_6;
    c_1702316_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x1x0zz01xxx0z11zz0x1x0xzxz111zxzxxzxzzxzzxxzzzzxxxxzzzxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
