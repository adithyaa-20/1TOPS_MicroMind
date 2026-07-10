class c_1701466_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701466_6;
    c_1701466_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z101zz000z0zz01x0001x0xzz01z000zzzzzzzzzzzzzzzxzzzzxxzzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
