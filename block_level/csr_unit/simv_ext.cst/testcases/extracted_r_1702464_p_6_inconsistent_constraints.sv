class c_1702464_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702464_6;
    c_1702464_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzxz110x000zx1xz0z0z1zx1zz1xz1zzxzxxzzxzxzzzxxzzxzxzxzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
