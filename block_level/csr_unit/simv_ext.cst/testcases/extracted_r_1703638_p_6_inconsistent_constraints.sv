class c_1703638_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703638_6;
    c_1703638_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11x0xxzxz1101101z0xxxzxz110xzxzzzzzzzzxzzxzzzzxzxzxzzxzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
