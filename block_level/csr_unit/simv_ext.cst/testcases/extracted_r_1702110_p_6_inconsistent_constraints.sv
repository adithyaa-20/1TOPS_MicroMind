class c_1702110_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702110_6;
    c_1702110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1111110zz011z0z1x1zxx0z1xz11x0zxzzzxzzzxzxxzxxzxzxxxxxzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
