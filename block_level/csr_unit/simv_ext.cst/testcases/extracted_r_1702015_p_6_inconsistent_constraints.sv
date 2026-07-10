class c_1702015_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702015_6;
    c_1702015_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x1zx111xx11z000x0xx01z11101x1xxxxxxzzxzzzxxzzxzzzzxzzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
