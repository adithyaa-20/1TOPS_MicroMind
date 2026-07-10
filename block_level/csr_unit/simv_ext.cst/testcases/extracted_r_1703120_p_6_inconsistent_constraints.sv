class c_1703120_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703120_6;
    c_1703120_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx1z11z1zx1x1x1101x1z01xx00x11xxzzzxxxxzzzxzxzzxzxxxzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
