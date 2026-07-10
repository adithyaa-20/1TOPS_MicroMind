class c_1701971_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701971_6;
    c_1701971_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0010zzx01z0z1xzz1x1z0xxxx1x1x1z1xzzxzzzzzzzzzxzzxzzxzxzzzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
