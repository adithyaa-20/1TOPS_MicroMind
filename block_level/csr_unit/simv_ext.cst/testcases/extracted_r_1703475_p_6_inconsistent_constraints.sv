class c_1703475_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703475_6;
    c_1703475_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz11xxzzxzzxz01z10x01010111z11x0zzzxzzzzzxxzxzzxzxzxxxzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
