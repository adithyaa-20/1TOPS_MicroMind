class c_1704265_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704265_6;
    c_1704265_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011zxzxxzz1z1xx01xx0z0z0z01z0z1xxzxzzxxzxzzzxzzzzxxxxxzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
