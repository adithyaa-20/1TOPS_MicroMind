class c_1703446_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703446_6;
    c_1703446_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1z10xzz111101zz111xzz0xx11zx0zxzxzxxzzxzzxzxzxzzxxxzzzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
