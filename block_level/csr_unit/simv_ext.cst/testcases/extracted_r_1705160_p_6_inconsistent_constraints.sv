class c_1705160_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705160_6;
    c_1705160_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzxzzz0x10z1x0x11x0011zxz1x01xxxzxzxzxzxxzxxzxzxxxzxxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
