class c_1700498_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700498_6;
    c_1700498_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1x01xxzxxx1x00xx1x00zzz01xxx0xxzzzxzxzzxxxzzxxzxxzzxxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
