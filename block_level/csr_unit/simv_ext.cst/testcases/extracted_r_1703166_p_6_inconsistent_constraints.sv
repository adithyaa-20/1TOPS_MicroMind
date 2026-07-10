class c_1703166_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703166_6;
    c_1703166_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111z1xxx01zx110000zx01xxxxx1z0zxxxzxzzxzzzzxxxxxxxzzxzxxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
