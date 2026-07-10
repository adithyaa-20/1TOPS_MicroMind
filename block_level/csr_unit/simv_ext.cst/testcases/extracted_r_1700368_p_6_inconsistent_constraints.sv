class c_1700368_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700368_6;
    c_1700368_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z01x001x00z01zz10zz1zxxx01x1xzxxzzxxzxzxxzxzzzxxzzzzzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
