class c_1700148_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700148_6;
    c_1700148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01z0xxx100zxx001xx1xz1z000z001xzxxxxxzxzzxzxzxzxxzxxzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
