class c_1704959_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704959_6;
    c_1704959_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1000zzxx0zx00010101zx1x0z0xz1x0zxxzxxzxzxxxzzxzzxxxzxxxxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
