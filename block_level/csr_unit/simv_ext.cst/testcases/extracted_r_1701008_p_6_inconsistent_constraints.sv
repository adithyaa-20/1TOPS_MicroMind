class c_1701008_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701008_6;
    c_1701008_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxzz1xz010z1x00zz0z0xx0xx11x10zzxzxxxzxxzzxxxzzxxzzzzxzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
