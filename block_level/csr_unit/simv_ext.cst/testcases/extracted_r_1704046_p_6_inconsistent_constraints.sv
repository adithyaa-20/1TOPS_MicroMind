class c_1704046_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704046_6;
    c_1704046_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0011z0xx10110zx0z0110z01xxzz1zxxzxzxxzxzzzzzzxzxxzxxxzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
