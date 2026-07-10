class c_1703969_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703969_6;
    c_1703969_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010z1z0xz01z100x010zzxz10111x0xxzxzxxxxzxxzzzzzxxxxzzzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
