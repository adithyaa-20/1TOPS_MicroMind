class c_1701600_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701600_6;
    c_1701600_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x01xx1xxz1101xx11111zz11xx000zzxzxzzxxxxxzxzzzzxzxxzxzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
