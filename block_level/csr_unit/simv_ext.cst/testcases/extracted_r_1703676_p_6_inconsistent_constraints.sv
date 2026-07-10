class c_1703676_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703676_6;
    c_1703676_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000z0zx01xxz1xz11xz011101x10x1z1xzxzzxxzzzxxzxxxxzzzxxzxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
