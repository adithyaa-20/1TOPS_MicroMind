class c_1701582_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701582_6;
    c_1701582_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx111z0zz1zzz00x0x0zz0xx0z010xxzxxxzzzzzxzzzzxxxxxzxxxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
