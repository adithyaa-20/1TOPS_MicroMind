class c_1703326_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703326_6;
    c_1703326_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111111101xx1x110z0100z0z11x1000zzzzzzxxxxxzzxzzzzxzxzzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
