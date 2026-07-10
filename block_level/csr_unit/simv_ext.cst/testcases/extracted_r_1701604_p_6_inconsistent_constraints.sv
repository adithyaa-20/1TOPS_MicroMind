class c_1701604_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701604_6;
    c_1701604_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111zzz0xxx1z01z0zx0000z1x010x0xzzzzxzzzxxzzxzxxxzzzzzxxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
