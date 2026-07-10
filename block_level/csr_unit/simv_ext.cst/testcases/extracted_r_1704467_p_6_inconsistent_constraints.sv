class c_1704467_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704467_6;
    c_1704467_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x10xz0x0x0z11x0110z0zzz010101xxzzzzxxzxxzxzzzxxzzxzxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
