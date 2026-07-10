class c_1701412_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701412_6;
    c_1701412_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x100z10z1zzzxzzx110x1x0x01x1zzxzzzxzxzxzzxzzxxxzzzzxxzzxzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
