class c_1702046_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702046_6;
    c_1702046_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1101zz000z10z0xx1z1zzz1x0zx01000zxxxxzxzxxxzzzzzzxxxzzxzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
