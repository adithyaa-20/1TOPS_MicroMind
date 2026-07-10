class c_1700810_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700810_6;
    c_1700810_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z11z0x0zz0x0x1x0zx10z1x111101z1zxzzzxzzxzzzxxzzzzzzzzzzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
