class c_1701960_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701960_6;
    c_1701960_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x010xz1x010z0xxz0z0xx0xz10101xxxzxzzzxzxxxxxxxxxxxxzxxxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
