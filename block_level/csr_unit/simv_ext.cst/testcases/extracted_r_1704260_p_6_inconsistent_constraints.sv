class c_1704260_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704260_6;
    c_1704260_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzzx01z0xx00zz0xx1011z00z11zz1zxzxxxzzzzxzxzzxxzxxzzzxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
