class c_1702746_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702746_6;
    c_1702746_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x01z000zzxz0x1z10z000z1z010x00xxzxzxxxxxxzxxzxxxxzxzxxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
