class c_1700323_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700323_6;
    c_1700323_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0111x01z111xz0zx1001xx0z01xx1xzzzxxzzxxzxxzzzxxxxxxxxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
