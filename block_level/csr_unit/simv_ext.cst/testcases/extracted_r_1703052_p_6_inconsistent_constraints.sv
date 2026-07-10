class c_1703052_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703052_6;
    c_1703052_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0z1x1zz0zz01xxx0zxx10000x1x111zzzxzxzxzxxxzzxxxxzzxzxxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
