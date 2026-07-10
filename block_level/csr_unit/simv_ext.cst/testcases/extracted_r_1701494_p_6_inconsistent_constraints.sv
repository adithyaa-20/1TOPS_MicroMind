class c_1701494_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701494_6;
    c_1701494_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111x1x01z11zz11xxx0x00001zz1110xzxzzzxxxzxzzzzzzzzxzxxzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
