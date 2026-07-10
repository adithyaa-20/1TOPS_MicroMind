class c_1702386_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702386_6;
    c_1702386_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010x11z0z10z0001xxz0zzxz11xzxzzzxxxxxxzxxxxzxzxzzxzxzzzxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
