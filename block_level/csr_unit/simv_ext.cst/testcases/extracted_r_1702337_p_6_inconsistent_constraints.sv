class c_1702337_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702337_6;
    c_1702337_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx1x000zz011xxz0zz0xx0xx0z10zzxzzxxzzzxxzzxzzxxxzzxzxxzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
