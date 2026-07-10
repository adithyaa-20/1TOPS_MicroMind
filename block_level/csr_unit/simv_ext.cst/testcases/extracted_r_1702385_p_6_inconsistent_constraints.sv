class c_1702385_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702385_6;
    c_1702385_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xxxzz1zz1z110zx01z10xx0zx00x1xxzzzzxzxzxxzzzxxzzxzzzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
