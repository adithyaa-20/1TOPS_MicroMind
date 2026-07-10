class c_1703513_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703513_6;
    c_1703513_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xzzz10x0zxxz11z0z1x0x11x1xz0zxzxxzxzzxxzxzzzxzzxxzzzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
