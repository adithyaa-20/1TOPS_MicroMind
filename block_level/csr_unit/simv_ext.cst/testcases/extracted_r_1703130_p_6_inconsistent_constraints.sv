class c_1703130_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703130_6;
    c_1703130_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xx0z010z1z10000z1100x0z1z00x1zzzxzxxxzzxzxxzxzxzzxzzzzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
