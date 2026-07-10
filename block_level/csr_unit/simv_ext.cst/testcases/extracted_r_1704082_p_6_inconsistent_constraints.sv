class c_1704082_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704082_6;
    c_1704082_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x10zx0z11xx0110z1xxzx00z01x1zxzxzxxxzxxzzxzxzxzzzzxzzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
