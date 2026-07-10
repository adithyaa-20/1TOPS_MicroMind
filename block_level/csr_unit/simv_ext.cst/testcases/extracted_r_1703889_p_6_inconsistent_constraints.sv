class c_1703889_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703889_6;
    c_1703889_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101x0zxxxzx0z0zz01101x001xz1000xxxxzzxzzxxxxzxxxzxxxzxzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
