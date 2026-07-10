class c_1702798_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702798_6;
    c_1702798_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1z11zzzx1x010xzz1z1xzx0x1001xzxzzzzxxzzzzzzxzxzzzzzxxxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
