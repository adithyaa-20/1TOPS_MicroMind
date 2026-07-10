class c_1701333_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701333_6;
    c_1701333_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zzz1zxz1z11zxx1x000x1x00xz100zzxzxzxzzxxzzzxxzxzxxzzxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
