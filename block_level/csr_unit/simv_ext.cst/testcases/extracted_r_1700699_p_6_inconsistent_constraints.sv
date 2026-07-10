class c_1700699_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700699_6;
    c_1700699_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1011101xzx11001xxz0z01z1x0zz1z1xzzzzzzxzxxzxzxzzzxxzzzzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
