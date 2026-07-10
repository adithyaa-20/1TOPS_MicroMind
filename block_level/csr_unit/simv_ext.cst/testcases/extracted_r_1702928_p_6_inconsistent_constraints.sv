class c_1702928_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702928_6;
    c_1702928_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z0zzx0zx1000zz01xx00x100x11z1xzzxxxzxxzxzzxzzxzzzxxzzxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
