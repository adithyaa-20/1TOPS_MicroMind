class c_1700092_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700092_6;
    c_1700092_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx100z001zxz1z0000zzxz1xz1z0xx1xzzxxxzzxxzzxzzxxxzxzzxzxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
