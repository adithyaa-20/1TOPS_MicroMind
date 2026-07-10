class c_1705132_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705132_6;
    c_1705132_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zxzz00xx0111xz01x10x1z1z0z110xzxxxxxxzzxzzxzzzxxzxzzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
