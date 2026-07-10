class c_1704418_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704418_6;
    c_1704418_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zxz1x0zx1101xzz1x1xz1zx11x1x1xxzxxzzzzxxxzxzzxzxzzxzzzxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
