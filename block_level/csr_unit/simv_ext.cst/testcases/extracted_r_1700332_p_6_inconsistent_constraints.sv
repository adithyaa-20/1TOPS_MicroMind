class c_1700332_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700332_6;
    c_1700332_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz00zx01z101z10x10xx0z1zzzx1zx1zxzzzzxxxzzxxxxzxxzzzxxxxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
