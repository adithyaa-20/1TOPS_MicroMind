class c_1704699_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704699_6;
    c_1704699_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0z1x1z10z00xz0xx11z11z11z111xzxzxxxxzxxxzzxzzxzzzzzzxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
