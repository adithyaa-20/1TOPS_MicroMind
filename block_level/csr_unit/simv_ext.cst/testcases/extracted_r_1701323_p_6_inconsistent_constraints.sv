class c_1701323_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701323_6;
    c_1701323_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx0xzzx10xz0xx1zx11x10z0zzx0xzxzxzzzzxxzxxxxzxxzzxzzzzzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
