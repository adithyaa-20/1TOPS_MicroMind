class c_1704091_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704091_6;
    c_1704091_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x001x01z0zx1z0z10z0z0xx011zzz0xxxzzzzxzzzzxxxzzzzxzxxzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
