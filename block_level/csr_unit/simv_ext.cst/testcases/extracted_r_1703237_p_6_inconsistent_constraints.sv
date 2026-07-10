class c_1703237_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703237_6;
    c_1703237_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0x0xxxz10z1zx0100z0z0xzx00zz0zzxxzzxxxzxzxxzxzzxxzxzzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
