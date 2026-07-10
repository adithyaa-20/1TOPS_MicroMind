class c_1704742_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704742_6;
    c_1704742_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z0001z0x110xzz0011x1zxx01xzzxxzxxxxzxxzxxzxxxxzxxxzzzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
