class c_1704808_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704808_6;
    c_1704808_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x1x00x010xx000xx01z1xz1zzzz1xxxxxzzzxxzxzxxxzzzxxzzzzxzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
