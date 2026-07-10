class c_1704744_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704744_6;
    c_1704744_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0zxzxxxx0x00zx0xxz0110zx01x01zzxxzzxxxzxzxxxzxxzzzzzxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
