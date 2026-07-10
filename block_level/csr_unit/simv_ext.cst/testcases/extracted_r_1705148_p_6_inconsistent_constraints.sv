class c_1705148_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705148_6;
    c_1705148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxx1x0z10zzx0xx10z1x0x0z1xx1zz0xzxxzzxzzxzxzxxxxxxzzxzxzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
