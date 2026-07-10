class c_1703104_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703104_6;
    c_1703104_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z01010zz1x1010x10xxz101xx0100xxzzzzzzzxxzxxxxzzxxxxxzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
