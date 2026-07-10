class c_1703728_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703728_6;
    c_1703728_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz10xzzz0110x0zx0z0z0z10x0z0zz1xxxzxzzzzxzxzxzxzxxxzzzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
