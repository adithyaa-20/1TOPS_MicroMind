class c_1701064_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701064_6;
    c_1701064_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzxxz01xzzxz01011xzz011zxxz0zzzzzxzxxzxxzxxxzzxzxzzxxxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
