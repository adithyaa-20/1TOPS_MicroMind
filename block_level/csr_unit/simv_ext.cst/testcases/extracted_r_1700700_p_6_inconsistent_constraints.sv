class c_1700700_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700700_6;
    c_1700700_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xxx00xx0000x10z01x0111zx11xzzzxzxzzxxxzzzxzxzxzzzxzxzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
