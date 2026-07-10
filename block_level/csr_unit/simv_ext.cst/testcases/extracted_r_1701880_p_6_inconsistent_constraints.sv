class c_1701880_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701880_6;
    c_1701880_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xxzz01101xxzx01zx10x000x01z0zzzzxxxzzzxxzxzzxxzxxxxxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
