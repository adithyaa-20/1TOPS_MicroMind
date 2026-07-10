class c_1702795_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702795_6;
    c_1702795_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz000z1z0x00zz0xz01z010xx1z00zzzzzxxzzzxxzzxxxxxzxxxxxxxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
