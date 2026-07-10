class c_1700596_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700596_6;
    c_1700596_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11101xx1z01z01xxxz0x1zx11x0xzxzzzxxzxzxzzzxxzzzzzzxxxxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
