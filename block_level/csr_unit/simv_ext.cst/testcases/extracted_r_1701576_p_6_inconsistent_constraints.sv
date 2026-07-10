class c_1701576_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701576_6;
    c_1701576_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z1zxxxx100zx00z11z0z111101xzxxzzxzzzzxxzxxzzxxxxzzzzxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
