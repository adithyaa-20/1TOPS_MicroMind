class c_1702423_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702423_6;
    c_1702423_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxz0z0z1010xzxxzz11zz00xx0zz11zxzxzzzxxzzxzzxzxxzzzxzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
