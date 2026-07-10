class c_1704360_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704360_6;
    c_1704360_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0100100z1xxxx1x0z0111xz0x1x110xzzxxzxzxxxxzxxzzxxzzxxxzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
