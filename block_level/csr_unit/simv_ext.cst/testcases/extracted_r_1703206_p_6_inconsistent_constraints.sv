class c_1703206_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703206_6;
    c_1703206_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx10zx1z010z110zz1x10x0zz1z1zx0xxzxzxxxzxxzzzzzzxxzxzxzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
