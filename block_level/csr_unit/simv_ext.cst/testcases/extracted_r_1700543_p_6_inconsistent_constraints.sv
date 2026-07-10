class c_1700543_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700543_6;
    c_1700543_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01z01x1010zz1z0z001x1z11z1zx1xzxzxzzzxxxxzxzxzxxzzzxzzzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
