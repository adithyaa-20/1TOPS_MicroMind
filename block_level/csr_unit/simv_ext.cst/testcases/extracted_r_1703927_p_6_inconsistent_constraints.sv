class c_1703927_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703927_6;
    c_1703927_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxzz0zzxx1zx0z10x0101xxz00zzz1xzxxxzxzxxzxxzxxxxxzzxxzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
