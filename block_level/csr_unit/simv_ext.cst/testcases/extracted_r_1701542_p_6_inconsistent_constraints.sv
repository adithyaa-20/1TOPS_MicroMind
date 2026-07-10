class c_1701542_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701542_6;
    c_1701542_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z111zx11x1xxz110xx0111xx01z0xxxzxxxxzxzxxzzxxzzxzzzxxzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
