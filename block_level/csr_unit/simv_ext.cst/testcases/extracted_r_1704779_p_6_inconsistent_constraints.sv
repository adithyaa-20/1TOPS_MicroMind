class c_1704779_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704779_6;
    c_1704779_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zx01z0011x1x1zx1z1zxx00xz1xzx0xzxxxzxxzxxzzxzzxzzzzzxxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
