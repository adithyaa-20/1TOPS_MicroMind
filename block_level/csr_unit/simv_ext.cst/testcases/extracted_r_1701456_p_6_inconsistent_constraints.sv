class c_1701456_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701456_6;
    c_1701456_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x10z0xz1x1xzxx0zxzxx111zzz1x1zzzzzzzxzxxzzzxxzzzzzxxzzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
