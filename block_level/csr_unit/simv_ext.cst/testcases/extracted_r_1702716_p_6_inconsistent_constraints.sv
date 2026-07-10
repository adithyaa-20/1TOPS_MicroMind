class c_1702716_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702716_6;
    c_1702716_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z011z111zxxxz11101xx0zx1z0z1zzxxxxxxzxzxzzxxzxzxxzxzzzxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
