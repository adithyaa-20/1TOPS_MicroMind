class c_1701307_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701307_6;
    c_1701307_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zxxz00zz101zzz10x0z1z0zz1xzxx1zxxzxxzzxzxzzzxxzxxxzxxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
