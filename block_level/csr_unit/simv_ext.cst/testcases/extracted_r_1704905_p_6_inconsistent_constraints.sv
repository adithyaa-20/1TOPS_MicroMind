class c_1704905_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704905_6;
    c_1704905_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x10zz1x010111z0z1z01z0xx00z1xxxzzxxzxzzxxxzxxxxxzzzxxxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
