class c_1700213_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700213_6;
    c_1700213_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zz0x0x01z000x1zxzx01z00xxzzzzzzzzxzxxzzzxzzxxzxxxzzzxxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
