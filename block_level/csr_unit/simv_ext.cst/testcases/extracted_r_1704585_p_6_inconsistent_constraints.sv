class c_1704585_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704585_6;
    c_1704585_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx1xzxzxz0x000z01z000xx00z011xzxzzzzzzzxxxxxzxxzxxxxzxzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
