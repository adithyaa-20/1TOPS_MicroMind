class c_1700980_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700980_6;
    c_1700980_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zx0x1z01z1100zz1zzxxz01110110xxxzxxxxxxxzzzxxzxxzzxxxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
