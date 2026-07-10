class c_1701449_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701449_6;
    c_1701449_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx1xx1zxx00x0x1xz10110z0100z11zzxxzzzzxzxxxzzzxzxzzzxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
