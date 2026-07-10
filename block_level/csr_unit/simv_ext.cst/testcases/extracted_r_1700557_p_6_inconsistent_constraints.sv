class c_1700557_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700557_6;
    c_1700557_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxx0x1zx01x01xxx11000000z0xxx0zxxzxxxzxxzzxzzzzxzxzxzzzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
