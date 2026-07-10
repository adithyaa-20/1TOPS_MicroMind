class c_1701030_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701030_6;
    c_1701030_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzz000z0z1xxz00z0xx1x1x1x00zx0xxxxxzxxzxxzzzzxxxzzxxxxxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
