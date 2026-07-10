class c_1701187_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701187_6;
    c_1701187_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z1z01xxx0zxx1x0zx01x00z1zx1z1zzzxzzzzxzzzzxzxzxzxzzxzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
