class c_1700206_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700206_6;
    c_1700206_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0z0101xx11x0xx0zzzx0x000zx11x1xzzxzzzxxzzzzxxxxxxzzxxzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
