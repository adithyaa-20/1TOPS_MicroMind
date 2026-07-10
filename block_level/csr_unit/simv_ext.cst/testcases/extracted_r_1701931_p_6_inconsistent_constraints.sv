class c_1701931_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701931_6;
    c_1701931_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxx1x00x00z11xz01z111zz1100zx1zzzxzzzzxxzxzxzxxzzzxzzxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
