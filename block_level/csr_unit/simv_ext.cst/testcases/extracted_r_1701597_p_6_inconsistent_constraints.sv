class c_1701597_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701597_6;
    c_1701597_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx11xx1zz00zz01zx1x1x0x11x0zx11zzzzzzzzzzxzzxxxxxxzzzzxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
