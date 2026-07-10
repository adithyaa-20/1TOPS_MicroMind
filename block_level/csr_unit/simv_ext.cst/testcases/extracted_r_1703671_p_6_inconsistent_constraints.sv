class c_1703671_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703671_6;
    c_1703671_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000100zx111zz1000xxz110zzx101100zzzzxxzzzxzzzxxzxzxxxxxxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
