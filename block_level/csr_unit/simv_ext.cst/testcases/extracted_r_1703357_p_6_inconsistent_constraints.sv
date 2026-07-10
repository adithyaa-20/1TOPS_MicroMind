class c_1703357_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703357_6;
    c_1703357_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101zx00zzxzxx10zxxx0x1z0zz10x1xzxzzzxzzzxxzzxxzxzxzzzxzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
