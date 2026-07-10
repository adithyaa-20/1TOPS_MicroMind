class c_1703503_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703503_6;
    c_1703503_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000000z0x0101zzzz1x1z11z0x01x0x1xxxxxxzxxxxzzzzzzzzzzzxzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
