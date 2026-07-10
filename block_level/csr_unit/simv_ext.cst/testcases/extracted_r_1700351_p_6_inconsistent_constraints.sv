class c_1700351_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700351_6;
    c_1700351_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z1zxz1xz111x1zz1x0xxx0x1zz1x0xxzzxxzzzzzxxzxxzxzzzxzzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
