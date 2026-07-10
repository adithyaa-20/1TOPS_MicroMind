class c_1700684_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700684_6;
    c_1700684_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1xzx0zz00z10101z0z1xzz01z110zxxzxxxzzzxxzzzxzxzxxxxzzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
