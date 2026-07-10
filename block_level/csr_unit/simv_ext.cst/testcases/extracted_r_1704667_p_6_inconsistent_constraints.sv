class c_1704667_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704667_6;
    c_1704667_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xx0xzzx1x0xx100zx01x010110z1xzxxxxzxxzxxxxzxzzzxzxxzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
