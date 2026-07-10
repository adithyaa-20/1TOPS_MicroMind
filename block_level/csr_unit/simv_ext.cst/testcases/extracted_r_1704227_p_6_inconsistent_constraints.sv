class c_1704227_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704227_6;
    c_1704227_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx01z101x10x110xzxx100001x011xxzzxzxxzxzzzzxxzzzzzxzzzzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
