class c_1701798_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701798_6;
    c_1701798_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zz00zx11xx10xzx0xz0x10z0x10z10xzxzzzzxxzxxxzzxzzxxxxzxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
