class c_1700149_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700149_6;
    c_1700149_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1x0x1x01xz1x0z0z0x10zzx0xx10z0zxzzzxzxzzzxzzxxzzxzzzxzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
