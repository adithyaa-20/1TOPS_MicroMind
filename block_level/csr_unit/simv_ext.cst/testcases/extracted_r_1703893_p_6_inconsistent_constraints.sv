class c_1703893_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703893_6;
    c_1703893_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100z0xxzx000zzxz1z1xx1x11001x0xzzzzzxxxzxxzzxzzzzxzzxxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
