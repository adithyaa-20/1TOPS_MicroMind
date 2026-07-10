class c_1703748_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703748_6;
    c_1703748_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0x10z010z01x110x0z11x011z00zzxzzzxzzzzxxzxzzxzxzxzxzzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
