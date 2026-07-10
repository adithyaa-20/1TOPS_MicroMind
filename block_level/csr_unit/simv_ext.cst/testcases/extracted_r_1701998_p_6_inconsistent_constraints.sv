class c_1701998_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701998_6;
    c_1701998_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0xx1xzx1xxx01x11z001zx01z0z10zxxxzxzxzxxxxxzxzxxxxzxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
