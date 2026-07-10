class c_1704120_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704120_6;
    c_1704120_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110xz01xx0x1100z1zx01001xx01z1xxzzxxxzxxxxxxzxxzxxxxzzzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
