class c_1702047_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702047_6;
    c_1702047_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x10z01z101x1x01z0z0z101x1x1x001xzzzxxzxxzzzzzxxzzxxxxxxxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
