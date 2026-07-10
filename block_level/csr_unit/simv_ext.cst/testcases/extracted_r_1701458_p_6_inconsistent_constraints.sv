class c_1701458_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701458_6;
    c_1701458_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx0xzzzzxz0z0xxx0z01011x0xx0zzzxzzzxzzxzxxxzzzxxzxzxzxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
