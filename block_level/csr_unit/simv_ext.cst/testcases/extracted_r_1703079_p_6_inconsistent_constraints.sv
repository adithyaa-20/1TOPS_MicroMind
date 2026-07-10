class c_1703079_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703079_6;
    c_1703079_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zx0z1xz0zz0x01zzzxxx1z00x0000zzzzzxxzzzzzxzzxxzzxxzzxzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
