class c_1704760_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704760_6;
    c_1704760_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zz01110zzzxzx101x00xxx0x10z0zzxzxxxxzzzzxxzzzzxxzzzxxzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
