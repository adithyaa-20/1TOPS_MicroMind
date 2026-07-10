class c_1704103_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704103_6;
    c_1704103_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z10111x10x0000z1z0xxz0xx0x111zxxxzxzzzxzzxxzxxxxzzzzzxzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
