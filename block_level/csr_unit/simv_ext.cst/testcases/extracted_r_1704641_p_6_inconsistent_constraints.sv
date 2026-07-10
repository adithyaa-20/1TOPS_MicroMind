class c_1704641_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704641_6;
    c_1704641_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x111z1x110x000x1x011101zx01x10xxzzzzzxxzzzzxzzzzxxzxxxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
