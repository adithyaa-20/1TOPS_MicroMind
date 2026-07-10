class c_1701995_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701995_6;
    c_1701995_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00x1zxxzxxzxxzxzzz000z0z1100x0xxxzxzzxzzxxzzzzzxzxzzxxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
