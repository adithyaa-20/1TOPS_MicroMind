class c_1704053_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704053_6;
    c_1704053_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xz00x0zz1zzz1z11z1z1z01xx1010zzxzxzzzzxzzxxzxxzxzxzxzxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
