class c_1701262_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701262_6;
    c_1701262_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1zz11z11x00zz11x1zx011xzzx10zzzxxxzxzzxxxxxxxzxzxzzzzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
