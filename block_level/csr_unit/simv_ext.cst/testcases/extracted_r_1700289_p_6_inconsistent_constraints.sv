class c_1700289_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700289_6;
    c_1700289_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx1x11x01z01z010zz0xx1zxx00zx11xxxxxxxxxxzxxzxxzzxzxxxxxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
