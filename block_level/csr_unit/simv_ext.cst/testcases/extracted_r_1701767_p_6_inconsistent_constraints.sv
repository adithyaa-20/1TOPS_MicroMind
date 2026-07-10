class c_1701767_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701767_6;
    c_1701767_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100z1x111zzz0xxz0x11x001010xzzxzzzxzzxxzzzxzxxxzzxzzzxzzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
